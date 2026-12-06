
note
	description: "[
		An image consisting of a rectangular array of HSB colors.
		Each pixel stores hue, saturation, brightness, and alpha as
		8-bit values packed into a NATURAL_32.

		Each pixel is stored as a NATURAL_32 containing four 8-bit
		color components in the following bit positions:

			31             24 23            16 15             8 7                  0
			-------------------------------------------------------------------
			|      Alpha     | Brightness | Saturation  |      Hue       |
			-------------------------------------------------------------------

		Pixels are stored in row-major order, from left to right
		and top to bottom.
		]"
	author: "Jimmy J. Johnson"
	date: "11/21/26"

class
	HSB_IMAGE

inherit

	ANY
		redefine
			copy,
			is_equal
		end

create
	make,
	make_filled,
	make_from_pixels,
	make_from_rgba_pixels

feature {NONE} -- Initialization

	make (a_width, a_height: INTEGER)
			-- Create an image of `a_width' by `a_height',
			-- filled with opaque black pixels.
		require
			positive_width: a_width > 0
			positive_height: a_height > 0
		local
			c: HSB_COLOR
		do
			create c
			make_filled (a_width, a_height, c)
		ensure
			correct_width: width = a_width
			correct_height: height = a_height
		end

	make_filled (a_width, a_height: INTEGER; a_color: HSB_COLOR)
			-- Create an image of `a_width' by `a_height',
			-- filled with `a_color'.
		require
			positive_width: a_width > 0
			positive_height: a_height > 0
		do
			original_width := a_width
			original_height := a_height
			create original_pixels.make_filled (packed_color (a_color), a_width * a_height)
		ensure
			correct_width: width = a_width
			correct_height: height = a_height
		end

	make_from_pixels (a_width, a_height: INTEGER; a_pixels: SPECIAL [NATURAL_32])
			-- Create an image from packed HSB pixel data.
		require
			positive_width: a_width > 0
			positive_height: a_height > 0
			correct_pixel_count: a_pixels.count = a_width * a_height
		do
			original_width := a_width
			original_height := a_height
			original_pixels := a_pixels.twin
		ensure
			correct_width: width = a_width
			correct_height: height = a_height
			correct_pixel_count: original_pixels.count = a_width * a_height
		end

	make_from_rgba_pixels (a_width, a_height: INTEGER; a_pixels: SPECIAL [NATURAL_32])
			-- Create an image from pixels packed in AABBGGRR order.
		require
			positive_width: a_width > 0
			positive_height: a_height > 0
			correct_pixel_count: a_pixels.count = a_width * a_height
		local
			i: INTEGER
		do
			original_width := a_width
			original_height := a_height
			create original_pixels.make_filled (0, a_pixels.count)
			from
				i := 0
			until
				i = a_pixels.count
			loop
				original_pixels.put (packed_hsb_from_rgba_32 (a_pixels [i]), i)
				i := i + 1
			end
		ensure
			correct_width: width = a_width
			correct_height: height = a_height
			correct_pixel_count: original_pixels.count = a_width * a_height
		end

feature -- Access

	width: INTEGER
			-- Width of the current image.
		do
			if attached modified_pixels then
				Result := modified_width
			else
				Result := original_width
			end
		end

	height: INTEGER
			-- Height of the current image.
		do
			if attached modified_pixels then
				Result := modified_height
			else
				Result := original_height
			end
		end

	brightness_delta: INTEGER_32
			-- The change in brightness from the original image

	saturation_delta: INTEGER
			-- The change in saturation from the origial image

	hue_delta: INTEGER_32
			-- The change in hue from the original image

	alpha_delta: INTEGER_32
			-- The change in alpha from the original image

	grayscale_hue: NATURAL_8
			-- Hue that remains fully colored in grayscale mode

	grayscale_hue_tolerance: INTEGER_32
			-- Maximum hue distance from `grayscale_hue' that remains fully colored

feature -- Status report

	is_grayscale: BOOLEAN
			-- Is grayscale display enabled?

feature -- Status setting

	toggle_grayscale
			-- Set whether grayscale display is enabled.
		do
			is_grayscale := not is_grayscale
		ensure
			definition: is_grayscale = not old is_grayscale
		end

feature -- Query

	pixel (a_x, a_y: INTEGER): HSB_COLOR
			-- Color of the pixel at (`a_x', `a_y').
		require
			valid_x: a_x >= 0 and a_x < width
			valid_y: a_y >= 0 and a_y < height
		local
			p: NATURAL_32
			h, s, b, a: NATURAL_8
		do
			p := pixels.item (pixel_index (a_x, a_y))
			h := (p & 255).to_natural_8
			s := ((p |>> 8) & 255).to_natural_8
			b := ((p |>> 16) & 255).to_natural_8
			a := (p |>> 24).to_natural_8
			create Result.make_with_alpha (
				h.to_integer_32,
				s.to_integer_32,
				b.to_integer_32,
				a.to_integer_32)
		end

	rgba_32_at (a_x, a_y: INTEGER): NATURAL_32
			-- RGBA components of pixel at (`a_x', `a_y'),
			-- packed in AABBGGRR byte order.
		require
			valid_x: a_x >= 0 and a_x < width
			valid_y: a_y >= 0 and a_y < height
		do
			Result := rgba_32_from_packed (pixels [a_y * width + a_x])
		end

	rgba_pixels: SPECIAL [NATURAL_32]
			-- Pixels converted to RGBA, packed in AABBGGRR byte order.
			-- Stored in row-major order.
		local
			area: SPECIAL [NATURAL_32]
			i: INTEGER
		do
			area := pixels
			create Result.make_filled (0, area.count)
			from
				i := 0
			until
				i = area.count
			loop
				Result.put (rgba_32_from_packed (area [i]), i)
				i := i + 1
			end
		end

	over (a_other: HSB_IMAGE): HSB_IMAGE
			-- New image resulting from compositing Current over `a_other'.
			-- Current is the foreground; `a_other' is the background.
			-- The result has the dimensions of `a_other'.
			-- Current is centered over `a_other'.
		local
			fp, bp: SPECIAL [NATURAL_32]		-- Foreground and background pixels.
			rp: SPECIAL [NATURAL_32]			-- Result pixels.
			fw, fh: INTEGER									-- Foreground width and height.
			bw, bh: INTEGER								-- Background width and height.
			fx, fy: INTEGER									-- Foreground starting coordinates.
			bx, by: INTEGER								-- Background starting coordinates.
			ow, oh: INTEGER								-- Overlap width and height.
			fi, bi: INTEGER									-- Foreground and background pixel indices.
			x, y: INTEGER									-- Coordinates within the overlap.
		do
				-- Get packed HSB formated pixel data
			fp := pixels
			bp := a_other.pixels
				-- Copy all background pixels into the resulting pixel data
			rp := bp.twin
				-- Get dimensions of foreground and background image
			fw := width
			fh := height
			bw := a_other.width
			bh := a_other.height
				-- Calculate the centered overlap.
			fx := (fw - bw).max (0) // 2
			fy := (fh - bh).max (0) // 2
			bx := (bw - fw).max (0) // 2
			by := (bh - fh).max (0) // 2
				-- Get the overlapped dimensions
			ow := fw.min (bw)
			oh := fh.min (bh)
				-- Composite only the overlapping pixels.
			from
				y := 0
			until
				y = oh
			loop
				from
					x := 0
				until
					x = ow
				loop
						-- Get foreground and background pixel indices
					fi := (fy + y) * fw + fx + x
					bi := (by + y) * bw + bx + x
						-- Find composite of a foreground and background pixels
					rp.put (over_packed_pixels (fp [fi], bp [bi]), bi)
					x := x + 1
				end
				y := y + 1
			end
				-- Make a new {HSB_IMAGE} from the composited pixels
			create Result.make_from_pixels (bw, bh, rp)
		ensure
			correct_width: Result.width = a_other.width
			correct_height: Result.height = a_other.height
		end

feature -- Element change

	set_brightness_delta (a_delta: INTEGER)
			-- Set the brightness adjustment to `a_delta'.
		do
			brightness_delta := a_delta
		ensure
			delta_assigned: brightness_delta = a_delta
		end

	set_saturation_delta (a_delta: INTEGER)
			-- Set the saturation adjustment to `a_delta'.
		do
			saturation_delta := a_delta
		ensure
			delta_assigned: saturation_delta = a_delta
		end

	set_hue_delta (a_delta: INTEGER)
			-- Set the hue adjustment to `a_delta'.
		do
			hue_delta := a_delta
		ensure
			delta_assigned: hue_delta = a_delta
		end

	set_alpha_delta (a_delta: INTEGER)
			-- Set the aplha adjustment to `a_delta'.
		do
			alpha_delta := a_delta
		ensure
			delta_assigned: alpha_delta = a_delta
		end

	set_grayscale_hue (a_hue: NATURAL_8)
			-- Set the hue that remains fully colored in grayscale mode.
		do
			grayscale_hue := a_hue
		ensure
			hue_set: grayscale_hue = a_hue
		end

	set_grayscale_hue_tolerance (a_tolerance: INTEGER)
			-- Set the hue tolerance that remains fully colored in grayscale mode.
		require
			valid_tolerance: a_tolerance >= 0 and a_tolerance <= 127
		do
			grayscale_hue_tolerance := a_tolerance
		ensure
			tolerance_set: grayscale_hue_tolerance = a_tolerance
		end

	set_pixel (a_x, a_y: INTEGER; a_color: HSB_COLOR)
			-- Set the pixel at (`a_x', `a_y') to `a_color'.
		require
			valid_x: a_x >= 0 and a_x < width
			valid_y: a_y >= 0 and a_y < height
		do
			pixels.put (packed_color (a_color), pixel_index (a_x, a_y))
		ensure
			pixel_set: pixel (a_x, a_y).is_equal (a_color)
		end

	set_pixel_from_rgba_32 (a_x, a_y: INTEGER; a_rgba: NATURAL_32)
			-- Set the pixel at (`a_x', `a_y') from packed RGBA data
			-- packed in AABBGGRR byte order.
		require
			valid_x: a_x >= 0 and a_x < width
			valid_y: a_y >= 0 and a_y < height
		do
			pixels.put (packed_hsb_from_rgba_32 (a_rgba), a_y * width + a_x)
		end

feature -- Basic operations

	restore
			-- Restore the original image.
		do
			modified_pixels := Void
			grayscale_pixels := Void
			modified_width := 0
			modified_height := 0
			brightness_delta := 0
			saturation_delta := 0
			grayscale_hue := 0
			grayscale_hue_tolerance := 0
			hue_delta := 0
			is_grayscale := False
		ensure
			modified_width_reset: modified_width = 0
			modified_height_reset: modified_height = 0
			original_restored: pixels = original_pixels
			original_width_restored: width = original_width
			original_height_restored: height = original_height
			brightness_restored: brightness_delta = 0
			saturation_restored: saturation_delta = 0
			hue_restored: hue_delta = 0
			grayscale_hue_restored: grayscale_hue = 0
			grayscale_tolerance_restored: grayscale_hue_tolerance = 0
			is_grayscale_restored: is_grayscale = False
		end

	recalculate
			-- Recalculate modified pixels from the original image
			-- using the current adjustment settings.
		local
			i: INTEGER
			p: NATURAL_32
			h, s, b, a: INTEGER
			mod_p: like modified_pixels
			gray_p: like grayscale_pixels
		do
				-- Reuse existing storage, or allocate it if needed.
			if attached modified_pixels as m then
				mod_p := m
			elseif brightness_delta /= 0 or saturation_delta /= 0 or
								hue_delta /= 0 or alpha_delta /= 0 then
				prepare_modification
				mod_p := modified_pixels
			end
				-- Prepare grayscale pixel storage.
			if is_grayscale then
				if attached grayscale_pixels as gp then
					gray_p := gp
				else
					create gray_p.make_filled (0, original_pixels.count)
					grayscale_pixels := gray_p
				end
			else
				grayscale_pixels := Void
			end
				-- Rebuild `modified_pixels' from `original_pixels' using deltas
			if attached mod_p as mp then
				from
					i := 0
				until
					i = mp.count
				loop
					p := original_pixels [i]
						-- Adjust hue with circular wraparound.
					h := ((p & 0xFF).to_integer_32 + hue_delta) \\ 256
					if h < 0 then
						h := h + 256
					end
					p := (p & 0xFFFFFF00) | h.to_natural_32
						-- Adjust saturation.
					s := ((p |>> 8) & 0xFF).to_integer_32 + saturation_delta
					s := s.max (0).min (255)
					p := (p & 0xFFFF00FF) | (s.to_natural_32 |<< 8)
						-- Adjust brightness.
					b := ((p |>> 16) & 0xFF).to_integer_32 + brightness_delta
					b := b.max (0).min (255)
					p := (p & 0xFF00FFFF) | (b.to_natural_32 |<< 16)
						-- Adjust alpha proportionally.
					a := ((p |>> 24) & 0xFF).to_integer_32
					a := (a * (100 + alpha_delta) + 50) // 100
					a := a.min (255)
					p := (p & 0x00FFFFFF) | (a.to_natural_32 |<< 24)
					mp.put (p, i)
						-- Recalculate grayscale pixel if one exists.
					if attached gray_p as g then
						g.put (grayscale_packed_from_packed (p), i)
					end
					i := i + 1
				end
			elseif attached gray_p as g then
					-- No color adjustments: build grayscale from original pixels.
				from
					i := 0
				until
					i = g.count
				loop
					g.put (grayscale_packed_from_packed (original_pixels [i]), i)
					i := i + 1
				end
			end
		end

	copy (a_other: like Current)
			-- Copy `a_other' to Current.
			-- Duplicate the pixel storage.
		do
			if a_other /= Current then
					-- Copy the original image.
				original_width := a_other.original_width
				original_height := a_other.original_height
				original_pixels := a_other.original_pixels.twin
					-- Copy the modified image.
				modified_width := a_other.modified_width
				modified_height := a_other.modified_height
				if attached a_other.modified_pixels as p then
					modified_pixels := p.twin
				else
					modified_pixels := Void
				end
					-- Copy the grayscale image.
				if attached a_other.grayscale_pixels as p then
					grayscale_pixels := p.twin
				else
					grayscale_pixels := Void
				end
					-- Copy the adjustment settings.
				brightness_delta := a_other.brightness_delta
				saturation_delta := a_other.saturation_delta
				hue_delta := a_other.hue_delta
				alpha_delta := a_other.alpha_delta
				grayscale_hue := a_other.grayscale_hue
				grayscale_hue_tolerance := a_other.grayscale_hue_tolerance
				is_grayscale := a_other.is_grayscale
			end
		end

feature -- Comparison

	is_equal (a_other: like Current): BOOLEAN
			-- Is Current equal to `a_other'?
		do
			Result :=
				original_width = a_other.original_width and
				original_height = a_other.original_height and
				original_pixels ~ a_other.original_pixels and
				modified_width = a_other.modified_width and
				modified_height = a_other.modified_height and
				modified_pixels ~ a_other.modified_pixels and
				grayscale_pixels ~ a_other.grayscale_pixels and
				brightness_delta = a_other.brightness_delta and
				saturation_delta = a_other.saturation_delta and
				alpha_delta = a_other.alpha_delta and
				hue_delta = a_other.hue_delta and
				grayscale_hue = a_other.grayscale_hue and
				grayscale_hue_tolerance = a_other.grayscale_hue_tolerance and
				is_grayscale = a_other.is_grayscale
		end

feature {HSB_IMAGE} -- Implementation

	pixels: SPECIAL [NATURAL_32]
			-- Pixel storage of the current image.
		do
			if attached grayscale_pixels as p then
				Result := p
			elseif attached modified_pixels as p then
				Result := p
			else
				Result := original_pixels
			end
		end

	original_pixels: SPECIAL [NATURAL_32]
			-- Original image pixels.

	original_width: INTEGER
			-- Original image width.

	original_height: INTEGER
			-- Original image height.

	modified_pixels: detachable SPECIAL [NATURAL_32]
			-- Modified image pixels, if any.

	modified_width: INTEGER
			-- Modified image width.

	modified_height: INTEGER
			-- Modified image height.

	grayscale_pixels: detachable SPECIAL [NATURAL_32]
			-- Grayscale representation of the modified color pixels.

feature {NONE} -- Implementation

	prepare_modification
			-- Create modified pixel storage if not already present in
			-- preparation for modification
		do
			if not attached modified_pixels then
				modified_pixels := original_pixels.twin
				modified_width := original_width
				modified_height := original_height
			end
		end

	pixel_index (a_x, a_y: INTEGER): INTEGER
			-- Index of the pixel at (`a_x', `a_y').
		do
			Result := a_y * width + a_x
		end

	packed_color (a_color: HSB_COLOR): NATURAL_32
			-- Pack the HSB and alpha components of `a_color'.
			-- Layout: AABBGGHH (alpha, brightness, saturation, hue).
		do
			Result := a_color.hue.to_natural_32 |
				(a_color.saturation.to_natural_32 |<< 8) |
				(a_color.brightness.to_natural_32 |<< 16) |
				(a_color.alpha.to_natural_32 |<< 24)
		end

feature {NONE} -- Implementation

	packed_hsb_from_rgba_32 (a_rgba: NATURAL_32): NATURAL_32
			-- HSB representation of `a_rgba' packed in AABBGGRR order.
		local
			r, g, b: REAL_64
			diff_color, max_color, min_color, sum_color: REAL_64
			tmp: REAL_64
			h, s, v, a: NATURAL_32
		do
				-- Extract and normalize RGB components.
			r := (a_rgba & 255).to_real_64 / 255.0
			g := ((a_rgba |>> 8) & 255).to_real_64 / 255.0
			b := ((a_rgba |>> 16) & 255).to_real_64 / 255.0
				-- Determine the maximum, minimum, and difference.
			max_color := r.max (g).max (b)
			min_color := r.min (g).min (b)
			diff_color := max_color - min_color
				-- Calculate lightness.
			tmp := (max_color + min_color) / 2.0
			v := (tmp * 255.0).rounded.to_natural_32
				-- Calculate saturation.
			if diff_color = 0.0 then
				tmp := 0.0
			else
				sum_color := max_color + min_color
				if sum_color < 1.0 then
					tmp := diff_color / sum_color
				else
					tmp := diff_color / (2.0 - sum_color)
				end
			end
			s := (tmp * 255.0).rounded.to_natural_32
				-- Calculate hue.
			if diff_color = 0.0 then
				tmp := 0.0
			elseif max_color = r then
				tmp := (g - b) / diff_color
				if tmp < 0.0 then
					tmp := tmp + 6.0
				end
			elseif max_color = g then
				tmp := 2.0 + ((b - r) / diff_color)
			else
				tmp := 4.0 + ((r - g) / diff_color)
			end
			h := (tmp * 255.0 / 6.0).rounded.to_natural_32
				-- Preserve alpha and pack the HSB components.
			a := (a_rgba |>> 24) & 255
			Result := (a |<< 24) | (v |<< 16) | (s |<< 8) | h
		end

	rgba_32_from_packed (a_pixel: NATURAL_32): NATURAL_32
			-- RGBA components of `a_pixel', packed in AABBGGRR byte order.
		local
			h, sat, lit: REAL_64
			h_prime: REAL_64
			c, x, m: REAL_64
			r, g, b, a: REAL_64
			mod2: REAL_64
			i_value: INTEGER
			v: NATURAL_32
		do
				-- Extract and normalize HSB components.
			v := 0xFF
			h := (a_pixel & v).to_real_64 * 360.0 / 255.0
			sat := ((a_pixel |>> 8) & v).to_real_64 / 255.0
			lit := ((a_pixel |>> 16) & v).to_real_64 / 255.0
			a := ((a_pixel |>> 24) & v).to_real_64 / 255.0
				-- Calculate the intermediate HSL-to-RGB values.
			h_prime := h / 60.0
			c := (1.0 - (2.0 * lit - 1.0).abs) * sat
			mod2 := h_prime - (h_prime / 2.0).floor * 2.0
			x := c * (1.0 - (mod2 - 1.0).abs)
			i_value := h_prime.floor
				-- Determine the RGB components for the hue sector.
			inspect i_value
			when 0, 6 then
				r := c
				g := x
				b := 0.0
			when 1 then
				r := x
				g := c
				b := 0.0
			when 2 then
				r := 0.0
				g := c
				b := x
			when 3 then
				r := 0.0
				g := x
				b := c
			when 4 then
				r := x
				g := 0.0
				b := c
			when 5 then
				r := c
				g := 0.0
				b := x
			else
				r := 0.0
				g := 0.0
				b := 0.0
			end
				-- Add the lightness offset.
			m := lit - c / 2.0
			r := r + m
			g := g + m
			b := b + m
				-- Pack the RGBA components into AABBGGRR order.
			Result :=
				(r * 255.0).rounded.to_natural_32 |
				((g * 255.0).rounded.to_natural_32 |<< 8) |
				((b * 255.0).rounded.to_natural_32 |<< 16) |
				((a * 255.0).rounded.to_natural_32 |<< 24)
		end

	grayscale_rgba_32_from_packed (a_pixel: NATURAL_32): NATURAL_32
			-- Grayscale RGBA value of `a_pixel', packed in AABBGGRR byte order.
		local
			r, g, b, a: NATURAL_32
			y_prime: REAL_64
			rgba: NATURAL_32
			mask: NATURAL_32
			gray: NATURAL_32
		do
			rgba := rgba_32_from_packed (a_pixel)
			mask := 0xFF
				-- Get the masked values
			r := (rgba & mask)
			g := ((rgba |>> 8) & mask)
			b := ((rgba |>> 16) & mask)
			a := (rgba |>> 24) & mask
				-- Calculate grayscale value
			y_prime := r * 0.2126 + g * 0.7152 + b * 0.0722
			gray := y_prime.rounded.to_natural_32
				-- Pack the result intoo 32 bits
			Result := gray | (gray |<< 8) | (gray |<< 16) | (a |<< 24)
		end

	grayscale_packed_from_packed (a_pixel: NATURAL_32): NATURAL_32
			-- Return `a_pixel' with saturation reduced according to
			-- the grayscale hue and tolerance settings.
		local
			h, d, t, s: INTEGER
			p: NATURAL_32
		do
			p := a_pixel
			h := (p & 0xFF).to_integer_32
				-- Calculate the shortest circular hue distance.
			d := (h - grayscale_hue.to_integer_32).abs
			d := d.min (256 - d)
				-- Determine the saturation reduction.
			t := grayscale_hue_tolerance.max (1)
			if d > grayscale_hue_tolerance then
				s := ((p |>> 8) & 0xFF).to_integer_32
				s := (s * (t - (d - grayscale_hue_tolerance)).max (0)) // t
				p := (p & 0xFFFF00FF) | (s.to_natural_32 |<< 8)
			end
			Result := p
		end

	over_packed_pixels (a_foreground, a_background: NATURAL_32): NATURAL_32
			-- Return the result of compositing `a_foreground' over `a_background'.
			-- Use Porter-Duff source-over compositing in linear-light RGB.
		local
			foreground_rgba, background_rgba: NATURAL_32
			foreground_alpha, background_alpha, output_alpha: REAL_64
			r, g, b: REAL_64
			result_rgba: NATURAL_32
		do
			foreground_rgba := rgba_32_from_packed (a_foreground)
			background_rgba := rgba_32_from_packed (a_background)
				-- Extract normalized alpha values.
			foreground_alpha := ((foreground_rgba |>> 24) & 255).to_real_64 / 255.0
			background_alpha := ((background_rgba |>> 24) & 255).to_real_64 / 255.0
				-- Compute the output alpha.
			output_alpha := foreground_alpha + background_alpha * (1.0 - foreground_alpha)
				-- Calculate new values
			if output_alpha > 0.0 then
					-- Composite the red channel in linear light.
				r := srgb_to_linear ((foreground_rgba & 255).to_real_64 / 255.0)
				r := (r * foreground_alpha +
							srgb_to_linear (((background_rgba & 255).to_real_64 / 255.0)) *
							background_alpha * (1.0 - foreground_alpha)) / output_alpha
					-- Composite the green channel in linear light.
				g := srgb_to_linear (((foreground_rgba |>> 8) & 255).to_real_64 / 255.0)
				g := (g * foreground_alpha +
							srgb_to_linear (((background_rgba |>> 8) & 255).to_real_64 / 255.0) *
							background_alpha * (1.0 - foreground_alpha)) / output_alpha
					-- Composite the blue channel in linear light.
				b := srgb_to_linear (((foreground_rgba |>> 16) & 255).to_real_64 / 255.0)
				b := (b * foreground_alpha +
							srgb_to_linear (((background_rgba |>> 16) & 255).to_real_64 / 255.0) *
							background_alpha * (1.0 - foreground_alpha)) / output_alpha
					-- Convert the blended channels back to sRGB.
				r := linear_to_srgb (r)
				g := linear_to_srgb (g)
				b := linear_to_srgb (b)
			else
					-- Preserve the foreground RGB values when transparent.
				r := (foreground_rgba & 255).to_real_64 / 255.0
				g := ((foreground_rgba |>> 8) & 255).to_real_64 / 255.0
				b := ((foreground_rgba |>> 16) & 255).to_real_64 / 255.0
			end
				-- Clamp then pack the composited RGBA result.
			r := r.max (0.0).min (1.0)
			g := g.max (0.0).min (1.0)
			b := b.max (0.0).min (1.0)
			result_rgba :=
						((output_alpha * 255.0).rounded.to_natural_32 |<< 24) |
						((b * 255.0).rounded.to_natural_32 |<< 16) |
						((g * 255.0).rounded.to_natural_32 |<< 8) |
						(r * 255.0).rounded.to_natural_32
				-- Convert packed result
			Result := packed_hsb_from_rgba_32 (result_rgba)
		end

	srgb_to_linear (a_value: REAL_64): REAL_64
			-- Convert an sRGB channel value in the range 0.0 to 1.0
			-- to linear light.
		do
			if a_value <= 0.04045 then
				Result := a_value / 12.92
			else
				Result := ((a_value + 0.055) / 1.055).power (2.4)
			end
		end

	linear_to_srgb (a_value: REAL_64): REAL_64
			-- Convert a linear-light channel value in the range 0.0 to 1.0
			-- to sRGB.
		do
			if a_value <= 0.0031308 then
				Result := a_value * 12.92
			else
				Result := 1.055 * a_value.power (1.0 / 2.4) - 0.055
			end
		end

end
