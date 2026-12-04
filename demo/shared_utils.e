note
	description: "[
		Some useful features not belonging in any other class.
		]"
	author: "Jimmy J Johnson"
	date: "11/18/26"

class
	SHARED_UTILS

feature -- Basic operations

	color_to_ev_color (a_hsb_color: HSB_COLOR): EV_COLOR
			-- Convert `a_hsb_color' to an {EV_COLOR}
		local
			tup: TUPLE [red, green, blue, alpha: REAL_64]
		do
			tup := a_hsb_color.as_rgba
			create Result.make_with_rgb (tup.red.truncated_to_real,
															 tup.green.truncated_to_real,
															 tup.blue.truncated_to_real)
		end

	vision_rgba_32 (a_aabbggrr: NATURAL_32): NATURAL_32
			-- Convert AABBGGRR to Vision2's RRGGBBAA format,
			-- or vice versa.
		do
			Result :=
				((a_aabbggrr & 0x000000FF) |<< 24) |
				((a_aabbggrr & 0x0000FF00) |<< 8) |
				((a_aabbggrr & 0x00FF0000) |>> 8) |
				(a_aabbggrr |>> 24)
		end

	image_to_pixel_buffer (a_image: HSB_IMAGE): EV_PIXEL_BUFFER
			-- Pixel buffer representation of `a_image'.
		local
			it: EV_PIXEL_BUFFER_ITERATOR
			p: EV_PIXEL_BUFFER_PIXEL
			a: SPECIAL [NATURAL_32]
			i: INTEGER
		do
			create Result.make_with_size (a_image.width, a_image.height)
			Result.lock
			it := Result.pixel_iterator
			a := a_image.rgba_pixels
			i := 0
			from
				it.start
			until
				it.after
			loop
				p := it.item
--				p.set_rgba_value (vision_rgba_32 (a_image.rgba_32_at (
--						(it.column - 1).to_integer_32, (it.row - 1).to_integer_32)))
				p.set_rgba_value (vision_rgba_32 (a [i]))
				i := i + 1
				it.forth
			end
			Result.unlock
		ensure
			result_size: Result.width = a_image.width and Result.height = a_image.height
			result_unlocked: not Result.is_locked
		end

	image_from_file (a_file_name: STRING_32): HSB_IMAGE
			-- Load an image from `a_file_name'.
		local
			b: EV_PIXEL_BUFFER
			it: EV_PIXEL_BUFFER_ITERATOR
			p: EV_PIXEL_BUFFER_PIXEL
		do
			create b
			b.set_with_named_file (a_file_name)
			create Result.make (b.width, b.height)
			b.lock
			it := b.pixel_iterator
			from
				it.start
			until
				it.after
			loop
				p := it.item
				Result.set_pixel_from_rgba_32 ((it.column - 1).to_integer_32, (it.row - 1).to_integer_32, vision_rgba_32 (p.rgba_value))
				it.forth
			end
			b.unlock
		ensure
			result_exists: Result /= Void
			result_width: Result.width > 0
			result_height: Result.height > 0
		end

end
