
note
	description: "[
		A view demonstrating HSB images, image blending, and selective color.
		]"
	author: "Jimmy J. Johnson"
	date: "11/21/26"
	copyright: "Copyright (c) 2026, Jimmy J. Johnson"
	license: "Eiffel Forum v2 (http://www.eiffel.com/licensing/forum.txt)"

class
	HSB_IMAGE_VIEW

inherit

	EV_HORIZONTAL_BOX
		redefine
			create_interface_objects,
			initialize,
			is_in_default_state
		end

inherit {NONE}

	SHARED_UTILS
		undefine
			default_create,
			copy,
			is_equal
		end

create
	default_create

feature {NONE} -- Initialization

	is_in_default_state: BOOLEAN = True
			-- Redefine to bypass the check

	create_interface_objects
			-- Create objects to be used by `Current' in `initialize'.
		local
			transparent_count, nontransparent_count: INTEGER
		do
			first_image := image_from_file ("./resources/butterfly.jpg")
			first_image_pixmap := image_to_pixel_buffer (first_image).to_pixmap
			first_image_modified_pixmap := image_to_pixel_buffer (first_image).to_pixmap

			second_image := image_from_file ("./resources/rainbow-medium.png")
			second_image_pixmap := image_to_pixel_buffer (second_image).to_pixmap
			second_image_modified_pixmap := image_to_pixel_buffer (second_image).to_pixmap

			blended_image := second_image.over (first_image)
			blended_image_pixmap := image_to_pixel_buffer (blended_image).to_pixmap
			blended_image_modified_pixmap := image_to_pixel_buffer (blended_image).to_pixmap

				-- Scrollable areas in which to place the pixmaps
			create first_image_modified_area
			create second_image_modified_area
			create blended_image_area
			create blended_image_modified_area
				-- Controls to change saturation and brightness of `image' and `second_image'
			create first_hue_spinner
			create first_saturation_spinner
			create first_brightness_spinner
			create first_alpha_spinner
			create second_hue_spinner
			create second_saturation_spinner
			create second_brightness_spinner
			create second_alpha_spinner
				-- Controls to control greyscale
			create first_grayscale_toggle_button
			create second_grayscale_toggle_button

			create first_restore_button.make_with_text ("Restore")
			create second_restore_button.make_with_text ("Restore")

			create first_grayscale_hue_spinner
			create second_grayscale_hue_spinner
			create first_grayscale_tolerance_spinner
			create second_grayscale_tolerance_spinner
			Precursor {EV_HORIZONTAL_BOX}
		end

	initialize
			-- Set up the view.
		do
			Precursor {EV_HORIZONTAL_BOX}
			first_image_pixmap.set_minimum_size (100, 100)
			first_image_modified_pixmap.set_minimum_size (100, 100)
			second_image_pixmap.set_minimum_size (100, 100)
			second_image_modified_pixmap.set_minimum_size (100, 100)

			first_hue_spinner.value_range.resize (-128, 127)
			first_saturation_spinner.value_range.resize (-255, 255)
			first_brightness_spinner.value_range.resize (-255, 255)
			first_alpha_spinner.value_range.resize (-100, 100)
			first_alpha_spinner.disable_sensitive

			second_hue_spinner.value_range.resize (-128, 127)
			second_saturation_spinner.value_range.resize (-255, 255)
			second_brightness_spinner.value_range.resize (-255, 255)
			second_alpha_spinner.value_range.resize (-100, 100)

			first_grayscale_toggle_button.set_text ("Grayscale")
			second_grayscale_toggle_button.set_text ("Grayscale")

			first_grayscale_hue_spinner.value_range.resize (-1, 256)
			second_grayscale_hue_spinner.value_range.resize (-1, 256)

			first_grayscale_tolerance_spinner.value_range.resize (1, 127)
			second_grayscale_tolerance_spinner.value_range.resize (1, 127)

			add_actions
			add_widgets
--			set_minimum_size (300, 300)
		end

	add_widgets
			-- Add image panels to the view.
		local
			p: EV_VERTICAL_BOX
		do
			p := new_panel (1)
			extend (p)
			p := new_panel (2)
			extend (p)
			p := new_panel (3)
			extend (p)
			p.disable_sensitive
		end

	new_panel (a_index: INTEGER): EV_VERTICAL_BOX
			-- Create one of the three panals
		local
			a, a2, a3: EV_VERTICAL_BOX
		do
			create Result
			a := new_pixmap_area (a_index)
			Result.extend (a)
			a2 := new_button_area (a_index)
			Result.extend (a2)
			Result.disable_item_expand (a2)
			a3 := new_grayscale_area (a_index)
			Result.extend (a3)
			Result.disable_item_expand (a3)
		end

	new_pixmap_area (a_index: INTEGER): EV_VERTICAL_BOX
			-- Create an area containing two pixmaps
		local
			f: EV_FRAME
		do
			create Result
			Result.set_padding (8)
			Result.set_border_width (8)
			if a_index = 1 then
				create f.make_with_text ("Pixmap")
				f.extend (first_image_pixmap)
				Result.extend (f)
				create f.make_with_text ("Pixmap - Modified")
				first_image_modified_area := f
				f.extend (first_image_modified_pixmap)
				Result.extend (f)
			elseif a_index = 2 then
				create f.make_with_text ("Second Pixmap")
				f.extend (second_image_pixmap)
				Result.extend (f)
				create f.make_with_text ("Second Pixmap - Modified")
				second_image_modified_area := f
				f.extend (second_image_modified_pixmap)
				Result.extend (f)
			elseif a_index = 3 then
				create blended_image_area.make_with_text ("Blended Pixmap")
				blended_image_area.extend (blended_image_pixmap)
				Result.extend (blended_image_area)
				create blended_image_modified_area.make_with_text ("Blended Pixmap - Modified")
				blended_image_modified_area.extend (blended_image_modified_pixmap)
				Result.extend (blended_image_modified_area)
			end
		end

	new_button_area (a_index: INTEGER): EV_VERTICAL_BOX
			-- Create an area containing the spinners and buttons
		require
			index_big_enough: a_index >= 1
			index_small_enough: a_index <= 3
		local
			v_box: EV_VERTICAL_BOX
			h_row, s_row, b_row, a_row: EV_HORIZONTAL_BOX
			lab: EV_LABEL
			sb: EV_SPIN_BUTTON
			r: INTEGER_INTERVAL
		do
			create Result
			Result.set_padding (8)
			Result.set_border_width (8)
			if a_index = 1 then
				h_row := new_spinner_row ("Hue", first_hue_spinner)
				s_row := new_spinner_row ("Saturation", first_saturation_spinner)
				b_row := new_spinner_row ("Brightness", first_brightness_spinner)
				a_row := new_spinner_row ("Alpha", first_alpha_spinner)
			elseif a_index = 2 then
				h_row := new_spinner_row ("Hue", second_hue_spinner)
				s_row := new_spinner_row ("Saturation", second_saturation_spinner)
				b_row := new_spinner_row ("Brightness", second_brightness_spinner)
				a_row := new_spinner_row ("Alpha", second_alpha_spinner)
			else
				h_row := new_spinner_row ("  na ", create {EV_SPIN_BUTTON})
				s_row := new_spinner_row ("  na ", create {EV_SPIN_BUTTON})
				b_row := new_spinner_row ("  na ", create {EV_SPIN_BUTTON})
				a_row := new_spinner_row ("  na ", create {EV_SPIN_BUTTON})
			end
			Result.extend (h_row)
			Result.extend (s_row)
			Result.extend (b_row)
			Result.extend (a_row)
			Result.disable_item_expand (s_row)
			Result.disable_item_expand (b_row)
			Result.disable_item_expand (a_row)
		end

	new_spinner_row (a_label: STRING; a_spinner: EV_SPIN_BUTTON): EV_HORIZONTAL_BOX
			-- Produce a labeled spinner
		local
			lab: EV_LABEL
		do
			create Result
			Result.set_padding (4)
			create lab.make_with_text (a_label)
				-- Add a spinner with its label
			lab.set_minimum_width (80)
			Result.extend (lab)
			Result.extend (a_spinner)
			Result.disable_item_expand (lab)
			Result.disable_item_expand (a_spinner)
		end

	new_grayscale_area (a_index: INTEGER): EV_VERTICAL_BOX
			-- Add a grayscale button to `a_panel'.
		local
			cb: EV_TOGGLE_BUTTON
			rb: EV_BUTTON
			gs_box: EV_HORIZONTAL_BOX
			hs: EV_HORIZONTAL_BOX
			rs: EV_HORIZONTAL_BOX
		do
			create Result
			Result.set_padding (8)
			Result.set_border_width (8)
			if a_index = 1 then
				cb := first_grayscale_toggle_button
				rb := first_restore_button
				hs := new_spinner_row ("    hue", first_grayscale_hue_spinner)
				rs := new_spinner_row ("     +/-", first_grayscale_tolerance_spinner)
			elseif a_index = 2 then
				cb := second_grayscale_toggle_button
				rb:= second_restore_button
				hs := new_spinner_row ("    hue", second_grayscale_hue_spinner)
				rs := new_spinner_row ("     +/-", second_grayscale_tolerance_spinner)
			else
				create cb.make_with_text ("  Not used")
				create rb.make_with_text ("  Not used")
				hs := new_spinner_row ("  na ", create {EV_SPIN_BUTTON})
				rs := new_spinner_row ("  na ", create {EV_SPIN_BUTTON})
			end
			create gs_box
			gs_box.set_border_width (8)
			gs_box.set_padding (8)
			gs_box.extend (cb)
			gs_box.extend (rb)
			gs_box.disable_item_expand (cb)
			gs_box.disable_item_expand (rb)
			Result.extend (gs_box)
			Result.extend (hs)
			Result.extend (rs)
		end

	add_actions
			-- Add agents to the widgets
		do
				-- Allow hue spinners to wrap
			first_grayscale_hue_spinner.change_actions.extend (agent wrap_spinner (first_grayscale_hue_spinner, ?))
			second_grayscale_hue_spinner.change_actions.extend (agent wrap_spinner (second_grayscale_hue_spinner, ?))
				-- Add actions to first-image spinners
			first_hue_spinner.change_actions.extend (agent on_modify_hue (first_image, ?))
			first_saturation_spinner.change_actions.extend (agent on_modify_saturation (first_image, ?))
			first_brightness_spinner.change_actions.extend (agent on_modify_brightness (first_image, ?))
			first_grayscale_toggle_button.select_actions.extend (agent on_toggle_grayscale (first_image))
			first_grayscale_hue_spinner.change_actions.extend (agent on_set_grayscale_hue (first_image, ?))
			first_grayscale_tolerance_spinner.change_actions.extend (agent on_set_grayscale_tolerance (first_image, ?))
			first_restore_button.select_actions.extend (agent on_restore (first_image))
				-- Add actions to second image spinners
			second_hue_spinner.change_actions.extend (agent on_modify_hue (second_image, ?))
			second_saturation_spinner.change_actions.extend (agent on_modify_saturation (second_image, ?))
			second_brightness_spinner.change_actions.extend (agent on_modify_brightness (second_image, ?))
			second_alpha_spinner.change_actions.extend (agent on_modify_alpha (second_image, ?))
			second_grayscale_toggle_button.select_actions.extend (agent on_toggle_grayscale (second_image))
			second_grayscale_hue_spinner.change_actions.extend (agent on_set_grayscale_hue (second_image, ?))
			second_grayscale_tolerance_spinner.change_actions.extend (agent on_set_grayscale_tolerance (second_image, ?))
			second_restore_button.select_actions.extend (agent on_restore (second_image))
			second_restore_button.select_actions.extend (agent on_restore (second_image))
		end

feature -- Basic operations (actions)

	wrap_spinner (a_spinner: EV_SPIN_BUTTON; a_value: INTEGER)
				-- Wrap hue spinner values into the valid range.	
		do
			if a_value < 0 or a_value > {HSB_COLOR}.max_value then
				a_spinner.change_actions.abort
				if a_value < 0 then
					a_spinner.set_value ({HSB_COLOR}.max_value)
				elseif a_value >  {HSB_COLOR}.max_value then
					a_spinner.set_value (0)
				end
			end
		end

	on_restore (a_image: HSB_IMAGE)
			-- Return `a_image' to its unmodified state.
		do
			a_image.restore
			a_image.recalculate
			if a_image = first_image then
				first_brightness_spinner.change_actions.block
				first_hue_spinner.set_value (0)
				first_saturation_spinner.set_value (0)
				first_brightness_spinner.set_value (0)
				first_grayscale_toggle_button.disable_select
				first_brightness_spinner.change_actions.resume
			elseif a_image = second_image then
				second_brightness_spinner.change_actions.block
				second_hue_spinner.set_value (0)
				second_saturation_spinner.set_value (0)
				second_brightness_spinner.set_value (0)
				second_grayscale_toggle_button.disable_select
				second_brightness_spinner.change_actions.resume
			end
			update_views (a_image)
		end

	on_modify_hue (a_image: HSB_IMAGE; a_value: INTEGER)
			-- Apply brightness adjustment `a_value' to `a_image'.
		do
			a_image.set_hue_delta (a_value)
			a_image.recalculate
			update_views (a_image)
		end

	on_modify_saturation (a_image: HSB_IMAGE; a_value: INTEGER)
			-- Apply brightness adjustment `a_value' to `a_image'.
		do
			a_image.set_saturation_delta (a_value)
			a_image.recalculate
			update_views (a_image)
		end

	on_modify_brightness (a_image: HSB_IMAGE; a_value: INTEGER)
			-- Apply brightness adjustment `a_value' to `a_image'.
		do
			a_image.set_brightness_delta (a_value)
			a_image.recalculate
			update_views (a_image)
		end

	on_modify_alpha (a_image: HSB_IMAGE; a_value: INTEGER)
			-- Apply brightness adjustment `a_value' to `a_image'.
		do
			a_image.set_alpha_delta (a_value)
			a_image.recalculate
			update_views (a_image)
		end

	on_toggle_grayscale (a_image: HSB_IMAGE)
			-- Toggle modified image between grayscale and color.
		do
			a_image.toggle_grayscale
			a_image.recalculate
			update_views (a_image)
		end

	on_set_grayscale_hue (a_image: HSB_IMAGE; a_value: INTEGER)
			-- Set the hue around which colors remain in a grayscale image
		require
			value_big_enough: a_value >= 0
			value_small_enough: a_value <= {HSB_COLOR}.max_value
		do
			a_image.set_grayscale_hue (a_value.as_natural_8)
			a_image.recalculate
			update_views (a_image)
		end

	on_set_grayscale_tolerance (a_image: HSB_IMAGE; a_value: INTEGER)
			-- Set the size of the color band around the value set in the grayscale-
			-- hue buttons which remain colored in gray-scale mode
		require
			value_big_enough: a_value >= 0
			value_small_enough: a_value <= {HSB_COLOR}.max_value
		do
			a_image.set_grayscale_hue_tolerance (a_value.as_natural_8)
			a_image.recalculate
			update_views (a_image)
		end

	update_views (a_image: HSB_IMAGE)
			-- Update displays based on which image has changed.
		do
			if a_image = first_image then
				first_image_modified_pixmap := image_to_pixel_buffer (first_image).to_pixmap
				first_image_modified_area.put (first_image_modified_pixmap)
			elseif a_image = second_image then
				second_image_modified_pixmap := image_to_pixel_buffer (second_image).to_pixmap
				second_image_modified_area.put (second_image_modified_pixmap)
			end
				-- Update blended image display.
			blended_image := second_image.over (first_image)
			blended_image_modified_pixmap := image_to_pixel_buffer (blended_image).to_pixmap

			blended_image_modified_area.put (blended_image_modified_pixmap)
		end

feature {NONE} -- Implementation

	first_image: HSB_IMAGE
			-- First image.

	second_image: HSB_IMAGE
			-- Second image.

	blended_image: HSB_IMAGE
			-- Blended image.

	update_blended_pixmaps
			-- Update the blended pixmaps from `blended_image'.
		local
			p: EV_PIXEL_BUFFER
			r: EV_RECTANGLE
		do
			p := image_to_pixel_buffer (blended_image)
			create r.make (0, 0, blended_image.width, blended_image.height)
			blended_image_pixmap.draw_sub_pixel_buffer (0, 0, p, r)
			blended_image_modified_pixmap.draw_sub_pixel_buffer (0, 0, p, r)
		end

feature {NONE} -- Implementation (widgets)

	first_image_modified_area: EV_FRAME
			-- Frame displaying the modified first image.

	second_image_modified_area: EV_FRAME
			-- Frame displaying the modified second image.

	blended_image_area: EV_FRAME
			-- Frame displaying the blended image.

	blended_image_modified_area: EV_FRAME
			-- Frame displaying the modified blended image.

	first_image_pixmap: EV_PIXMAP
			-- Pixmap for the first image.

	second_image_pixmap: EV_PIXMAP
			-- Pixmap for the second image.

	blended_image_pixmap: EV_PIXMAP
			-- Pixmap for the blended image.

	first_image_modified_pixmap: EV_PIXMAP
			-- Pixmap for the modified first image

	second_image_modified_pixmap: EV_PIXMAP
			-- Pixmap for the modified second image

	blended_image_modified_pixmap: EV_PIXMAP
			-- Pixmap for the modified blended image

	first_hue_spinner: EV_SPIN_BUTTON
			-- Changes the hue of the first image

	first_saturation_spinner: EV_SPIN_BUTTON
			-- Changes the saturation of the first image.

	first_brightness_spinner: EV_SPIN_BUTTON
			-- Changes the brightness of the first image.

	first_alpha_spinner: EV_SPIN_BUTTON
			-- Disabled alpha control for the first image.

	second_hue_spinner: EV_SPIN_BUTTON
			-- Changes the hue of the second image

	second_saturation_spinner: EV_SPIN_BUTTON
			-- Saturation of the second image

	second_brightness_spinner: EV_SPIN_BUTTON
			-- Brightness of the second image.

	second_alpha_spinner: EV_SPIN_BUTTON
			-- Alpha of the second image.

	first_grayscale_toggle_button: EV_TOGGLE_BUTTON
			-- Enable grayscale for the first image.

	second_grayscale_toggle_button: EV_TOGGLE_BUTTON
			-- Enable grayscale for the second image.

	first_restore_button: EV_BUTTON
			-- Revert the first image back to the original

	second_restore_button: EV_BUTTON
			-- Revert the second image back to the original

	first_grayscale_hue_spinner: EV_SPIN_BUTTON
			-- Selects a hue for grayscale filtering

	first_grayscale_tolerance_spinner: EV_SPIN_BUTTON
			-- Select a range, plus or minus, applied to the greyscale hue spinner

	second_grayscale_hue_spinner: EV_SPIN_BUTTON
			-- Selected hue grayscale filtering

	second_grayscale_tolerance_spinner: EV_SPIN_BUTTON
			-- Select a range, plus or minus, applied to the greyscale hue spinner

end
