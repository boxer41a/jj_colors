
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
	make_filled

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

feature -- Element change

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
		ensure
			original_restored: pixels = original_pixels
			original_width_restored: width = original_width
			original_height_restored: height = original_height
			brightness_restored: brightness_delta = 0
		end

	change_brightness (a_delta: INTEGER)
			-- Set the brightness adjustment to `a_delta'.
		local
			i: INTEGER
			p: NATURAL_32
			v: INTEGER
			d: INTEGER
			a: SPECIAL [NATURAL_32]
		do
			d := a_delta - brightness_delta
			if d /= 0 then
				prepare_modification
				if attached modified_pixels as m then
					a := m
					from
						i := 0
					until
						i = a.count
					loop
						p := a [i]
						v := ((p |>> 16) & 0xFF).to_integer_32 + d
						v := v.max (0).min (255)
						p := (p & 0xFF00FFFF) | (v.to_natural_32 |<< 16)
						a.put (p, i)
							-- Adjust grayscale image if one exists
						if attached grayscale_pixels as g then
							g.put (grayscale_packed_from_packed (p), i)
						end
						i := i + 1
					end
					brightness_delta := a_delta
				end
			end
		end

	toggle_grayscale
			-- Toggle between grayscale and color pixels
		local
			i: INTEGER
			a: SPECIAL [NATURAL_32]
			g: SPECIAL [NATURAL_32]
		do
			if attached grayscale_pixels then
				grayscale_pixels := Void
			else
				prepare_modification
				if attached modified_pixels as p then
					a := p
					create g.make_filled (0, a.count)
					from
						i := 0
					until
						i = a.count
					loop
						g.put (grayscale_packed_from_packed (a [i]), i)
						i := i + 1
					end
					grayscale_pixels := g
				end
			end
		end

	copy (a_other: like Current)
			-- Copy `other' to Current.
			-- Duplicate the pixel storage.
		do
			if a_other /= Current then
				original_width := a_other.original_width
				original_height := a_other.original_height
				original_pixels := a_other.original_pixels.twin
				modified_width := a_other.modified_width
				modified_height := a_other.modified_height
				if attached a_other.modified_pixels as p then
					modified_pixels := p.twin
				else
					modified_pixels := Void
				end
			end
		end

feature -- Comparison

	is_equal (a_other: like Current): BOOLEAN
			-- Is Current equal to `other'?
		do
			Result :=
				original_width = a_other.original_width and
				original_height = a_other.original_height and
				original_pixels ~ a_other.original_pixels and then
				modified_width = a_other.modified_width and
				modified_height = a_other.modified_height and
				modified_pixels ~ a_other.modified_pixels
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
			-- Return HSB representation of `a_rgba' packed in AABBGGRR order.
		local
			r, g, b: REAL_64
			diff_color, max_color, min_color, sum_color: REAL_64
			tmp: REAL_64
			h, s, v, a: NATURAL_32
		do
			r := (a_rgba & 255).to_real_64 / 255.0
			g := ((a_rgba |>> 8) & 255).to_real_64 / 255.0
			b := ((a_rgba |>> 16) & 255).to_real_64 / 255.0

			max_color := r.max (g).max (b)
			min_color := r.min (g).min (b)
			diff_color := max_color - min_color

			tmp := (max_color + min_color) / 2.0
			v := (tmp * 255.0).rounded.to_natural_32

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
			v := 0xFF
			h := (a_pixel & v).to_real_64 * 360.0 / 255.0
			sat := ((a_pixel |>> 8) & v).to_real_64 / 255.0
			lit := ((a_pixel |>> 16) & v).to_real_64 / 255.0
			a := ((a_pixel |>> 24) & v).to_real_64 / 255.0

			h_prime := h / 60.0
			c := (1.0 - (2.0 * lit - 1.0).abs) * sat
			mod2 := h_prime - (h_prime / 2.0).floor * 2.0
			x := c * (1.0 - (mod2 - 1.0).abs)
			i_value := h_prime.floor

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

			m := lit - c / 2.0
			r := r + m
			g := g + m
			b := b + m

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

			r := (rgba & mask)
			g := ((rgba |>> 8) & mask)
			b := ((rgba |>> 16) & mask)
			a := (rgba |>> 24) & mask

			y_prime := r * 0.2126 + g * 0.7152 + b * 0.0722
			gray := y_prime.rounded.to_natural_32

			Result := gray | (gray |<< 8) | (gray |<< 16) | (a |<< 24)
		end

	grayscale_packed_from_packed (a_pixel: NATURAL_32): NATURAL_32
			-- Grayscale HSB representation of `a_pixel'.
		do
			Result := packed_hsb_from_rgba_32 (grayscale_rgba_32_from_packed (a_pixel))
		end

end
