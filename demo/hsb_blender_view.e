note
	description: "[
		Draws a color over another to demonstrate blending of two
		{HSB_COLOR} objects using the `alpha' feature.
		The view has a `background' overwhich two overlapping areas,
		the `rectangle' and the `other_rectangle', are placed.  These
		two areas are alpha-blended with the background and with each
		other.  The overlaped area is divided into two regions, the
		`overlapped_rectangle' on the left and the `other_overlapped_-
		rectangle' on the right. 
		
		____________________________________________
		|                 `background'             |
		|                                          |
		|  ++++++++++++`rectangle'+++++++++++      |
		|  +                                +      |
		|  +                                +      |
		|  +  //////////////////////////////////// |
		|  +  /              :    other     +    / |
		|  +  /  overlapped  :  overlapped  +    / |
		|  +  /  rectangle   :  rectangle   +    / |
		|  +  /              :              +    / |
		|  +++/++++++++++++++++++++++++++++++    / |
		|     /                                  / |
		|     /                                  / |
		|     /       `other_rectangle'          / |
		|     //////////////////////////////////// |
		|                                          |
        |__________________________________________|

		The color for the `overlapped_rectangle'
		is produced by blending using an RGB formula (i.e. the HSB
		values are converted to red-blue-green values and alpha-blended).
		The color for the `other_overlapped_rectangle' is produced from
		a formula that uses the `hue', `saturation', and `brightness'
		values of the {HSB_COLOR} directly.

		I used EV_TEXT for the rectangular areas because they reacted
		well to color changes.  I tried with EV_MODEL_RECTANGLE in a
		EV_MODEL_WORLD, but they did not get drawn right away (i.e.
		there was an unaceptable delay between a spinner change and
		the color actually showing up.)
		]"
	author:    "Jimmy J. Johnson"
	date:      "11/11/23"
	copyright: "Copyright (c) 2023, Jimmy J. Johnson"
	license:   "Eiffel Forum v2 (http://www.eiffel.com/licensing/forum.txt)"

class
	HSB_BLENDER_VIEW

inherit

	EV_FRAME
		rename
			background_color as frame_background_color
		redefine
			create_interface_objects,
			initialize,
			is_in_default_state
		end

inherit {NONE}

	SHARED_UTILS
		undefine
			default_create,
			copy
		end

feature {NONE} -- Initialization

	create_interface_objects
			-- Create objects to be used by `Current' in `initialize'
			-- Implemented by descendants to create attached objects
			-- in order to adhere to void-safety due to the implementation
			-- bridge pattern.
		local
			s: STRING
			fac: HTML_EXTENDED_COLORS
		do
			Precursor {EV_FRAME}
			create fixed
			create fac
			background_color := fac.white.as_mutable
			rectangle_color := fac.red.as_mutable
			other_rectangle_color := fac.green.as_mutable
			overlapped_rectangle_color := fac.dark_gray
--			other_overlapped_rectangle_color := fac.silver
				-- explain label
			s := "tell me something"
			create explain_label.make_with_text (s)
				-- `background' and controls
			create background
--			background.disable_sensitive
			s := "R = 0.000%NG = 0.000%NB = 0.000 %
				% %N%
				%H = 0.000%NS = 0.000%NB = 0.000%Na = 0.000"
			create background_text.make_with_text (s)
			background_text.align_text_left
			create background_hue_label.make_with_text ("Hue")
			create background_saturation_label.make_with_text ("Saturation")
			create background_brightness_label.make_with_text ("Brighness")
			create background_alpha_label.make_with_text ("Alpha")
			create background_hue_spin.make_with_value_range (hue_range)
			create background_saturation_spin.make_with_value_range (range)
			create background_brightness_spin.make_with_value_range (range)
			create background_alpha_spin.make_with_value_range (range)
			background_alpha_spin.disable_sensitive
				-- `rectangle' and controls
			create rectangle
--			rectangle.disable_sensitive
			create rectangle_text.make_with_text (s)
			rectangle_text.align_text_left
			create background_text.make_with_text (s)
			create rectangle_hue_label.make_with_text ("Hue")
			create rectangle_saturation_label.make_with_text ("Saturation")
			create rectangle_brightness_label.make_with_text ("Brightness")
			create rectangle_alpha_label.make_with_text ("Alpha")
			create rectangle_hue_spin.make_with_value_range (hue_range)
			create rectangle_saturation_spin.make_with_value_range (range)
			create rectangle_brightness_spin.make_with_value_range (range)
			create rectangle_alpha_spin.make_with_value_range (range)
				-- `other_rectangle' and controls
			create other_rectangle
			create other_rectangle_text.make_with_text (s)
			other_rectangle_text.align_text_left
			create other_hue_label.make_with_text ("Hue")
			create other_saturation_label.make_with_text ("Saturation")
			create other_brightness_label.make_with_text ("Brightness")
			create other_alpha_label.make_with_text ("Alpha")
			create other_hue_spin.make_with_value_range (hue_range)
			create other_saturation_spin.make_with_value_range (range)
			create other_brightness_spin.make_with_value_range (range)
			create other_alpha_spin.make_with_value_range (range)
				-- `overlapped_rectangle' and text
			create overlapped_rectangle
			create overlapped_rectangle_text.make_with_text (s)
			overlapped_rectangle_text.align_text_left
--				-- `other_overlapped_rectangle' and text
--			create other_overlapped_rectangle
--			create other_overlapped_rectangle_text.make_with_text (s)
--			other_overlapped_rectangle_text.align_text_left
		end

	initialize
			-- Set up the view
		local
			fac: HTML_EXTENDED_COLORS
		do
			Precursor {EV_FRAME}
			set_border_width (4)
			set_style ({EV_FRAME_CONSTANTS}.ev_frame_lowered)
			set_text ("Blender View")
			extend (fixed)
				-- Add the `explain_label'
			fixed.extend (explain_label)
				-- Add the `background' and controls
			fixed.extend (background)
			fixed.extend (background_text)
			fixed.extend (background_hue_label)
			fixed.extend (background_saturation_label)
			fixed.extend (background_brightness_label)
			fixed.extend (background_alpha_label)
			fixed.extend (background_hue_spin)
			fixed.extend (background_saturation_spin)
			fixed.extend (background_brightness_spin)
			fixed.extend (background_alpha_spin)
				-- Add `rectangle' and controls
			fixed.extend (rectangle)
			fixed.extend (rectangle_text)
			fixed.extend (rectangle_hue_label)
			fixed.extend (rectangle_saturation_label)
			fixed.extend (rectangle_brightness_label)
			fixed.extend (rectangle_alpha_label)
			fixed.extend (rectangle_hue_spin)
			fixed.extend (rectangle_saturation_spin)
			fixed.extend (rectangle_brightness_spin)
			fixed.extend (rectangle_alpha_spin)
				-- Add `other_rectangle' and controls
			fixed.extend (other_rectangle)
			fixed.extend (other_rectangle_text)
			fixed.extend (other_hue_label)
			fixed.extend (other_saturation_label)
			fixed.extend (other_brightness_label)
			fixed.extend (other_alpha_label)
			fixed.extend (other_hue_spin)
			fixed.extend (other_saturation_spin)
			fixed.extend (other_brightness_spin)
			fixed.extend (other_alpha_spin)
				-- Add `overlapped_rectangle'
			fixed.extend (overlapped_rectangle)
			fixed.extend (overlapped_rectangle_text)
				-- Position the rectangles and text
			position_explain_label
			position_background
			position_rectangle
			position_other_rectangle
			position_overlapped_rectangle
				-- Initialize the colors of the rectangles
			create fac
			on_drop_color (background, color_to_ev_color (fac.black))
			on_drop_color (rectangle, color_to_ev_color (fac.red))
			on_drop_color (other_rectangle, color_to_ev_color (fac.green))
				-- Add actions to rectangles and controls
			add_actions
		end

feature {NONE} -- Implementation

	position_explain_label
			-- Position the `expain_label'
		local
			gap: INTEGER
			s: STRING
		do
			s := " Demonstrates color blending %N%N %
				% Two colored rectangles are placed over a background rectangle.  The%N %
				% two foreground rectangles are alpha blended with the background %N %
				% and are also blended together, giving middle area. "
			explain_label.set_text (s)
			explain_label.align_text_left
			fixed.set_item_position (explain_label, margin, margin)
		end

	position_background
			-- Position the `background' rectangle and controls
		local
			x, y, gap: INTEGER
		do
			gap := 4
				-- The background rectangle first, leaving room for controls

				-- Starting point is under the explain_label
			x := margin
			y := explain_label.y_position + explain_label.height + margin
				-- Position  first (i.e. `hue') label
			fixed.set_item_position (background_hue_label, x, y)
			y := background_hue_label.y_position + background_hue_label.height
				-- Position first (i.e. `hue' spinner) & reference off it for other spinners
			fixed.set_item_position (background_hue_spin, x, y)
			x := background_hue_spin.x_position + background_hue_spin.width + gap
			fixed.set_item_position (background_saturation_spin, x, y)
			x := background_saturation_spin.x_position + background_saturation_spin.width + gap
			fixed.set_item_position (background_brightness_spin, x, y)
			x := background_brightness_spin.x_position + background_brightness_spin.width + gap
			fixed.set_item_position (background_alpha_spin, x, y)
			y := background_hue_label.y_position
				-- Put other labels above the appropriate spinner
			y := background_hue_label.y_position
			x := background_saturation_spin.x_position
			fixed.set_item_position (background_saturation_label, x, y)
			x := background_brightness_spin.x_position
			fixed.set_item_position (background_brightness_label, x, y)
			x := background_alpha_spin.x_position
			fixed.set_item_position (background_alpha_label, x, y)
				-- Position the `background' rectangle
			x := background_hue_spin.x_position
			y := background_hue_spin.y_position + background_hue_spin.height + gap
			fixed.set_item_position (background, x, y)
			fixed.set_item_size (background, background_width, background_height)
				-- Position the `background_text'
			x := background.x_position + background.width - background_text.width - gap
			y := background.y_position + gap
			fixed.set_item_position (background_text, x, y)
		end

	position_rectangle
			-- Position the `rectangle' (i.e. the one underneath the
			-- `other_rectangle') and its controls.
		local
			s, gap: INTEGER
			x, y: INTEGER
		do
			gap := 4
			s := 50
				-- Red, green, blue spinner and labels
			x := background.x_position + margin + margin
			y := background.y_position + margin + margin
				-- position spinners first
			fixed.set_item_position (rectangle_hue_spin, x, y)
			x := rectangle_hue_spin.x_position + rectangle_hue_spin.width + gap
			fixed.set_item_position (rectangle_saturation_spin, x, y)
			x := rectangle_saturation_spin.x_position + rectangle_saturation_spin.width + gap
			fixed.set_item_position (rectangle_brightness_spin, x, y)
			x := rectangle_brightness_spin.x_position + rectangle_brightness_spin.width + gap
			fixed.set_item_position (rectangle_alpha_spin, x, y)
				-- now position labels over the spinners
			x := rectangle_hue_spin.x_position
			y := rectangle_hue_spin.y_position - rectangle_hue_label.height
			fixed.set_item_position (rectangle_hue_label, x, y)
			x := rectangle_saturation_spin.x_position
			fixed.set_item_position (rectangle_saturation_label, x, y)
			x := rectangle_brightness_spin.x_position
			fixed.set_item_position (rectangle_brightness_label, x, y)
			x := rectangle_alpha_spin.x_position
			fixed.set_item_position (rectangle_alpha_label, x, y)
				-- First `rectangle'
			x := rectangle_hue_spin.x_position
			y := rectangle_hue_spin.y_position + rectangle_hue_spin.height + gap
			fixed.set_item_position (rectangle, x, y)
			fixed.set_item_size (rectangle, rec_width, rec_height)
				-- Position the text
			x := rectangle.x_position + gap
			y := rectangle.y_position + gap + gap
			fixed.set_item_position (rectangle_text, x, y)
		end

	position_other_rectangle
			-- Position the `other_rectangle' and controls
		local
			gap: INTEGER
			x, y: INTEGER
			w, h: INTEGER
			r: INTEGER		-- right edge of a control
		do
			gap := 4
				-- Position `other_rectangle' relative to `rectangle'
			w := rec_width // overlap_ratio
			h := rec_height // overlap_ratio
			x := rectangle.x_position + w
			y := rectangle.y_position + h
			fixed.set_item_position (other_rectangle, x, y)
			fixed.set_item_size (other_rectangle, rec_width, rec_height)
				-- Other HSB spinners, right justify so start from right side
			y := other_rectangle.y_position + other_rectangle.height + gap
			x := other_rectangle.x_position + other_rectangle.width
			x := x - other_alpha_spin.width
			fixed.set_item_position (other_alpha_spin, x, y)
			x := other_alpha_spin.x_position - (other_brightness_spin.width + gap)
			fixed.set_item_position (other_brightness_spin, x, y)
			x := other_brightness_spin.x_position - (other_saturation_spin.width + gap)
			fixed.set_item_position (other_saturation_spin, x, y)
			x := other_saturation_spin.x_position - (other_hue_spin.width + gap)
			fixed.set_item_position (other_hue_spin, x, y)
				-- Other HSB labels
			x := other_hue_spin.x_position
			y := other_hue_spin.y_position + other_hue_spin.height
			fixed.set_item_position (other_hue_label, x, y)
			x := other_saturation_spin.x_position
			y := other_saturation_spin.y_position + other_saturation_spin.height
			fixed.set_item_position (other_saturation_label, x, y)
			x := other_brightness_spin.x_position
			y := other_brightness_spin.y_position + other_brightness_spin.height
			fixed.set_item_position (other_brightness_label, x, y)
			x := other_alpha_spin.x_position
			y := other_alpha_spin.y_position + other_alpha_spin.height
			fixed.set_item_position (other_alpha_label, x, y)
				-- Position the text
			x := other_rectangle.x_position + other_rectangle.width - other_rectangle_text.width - gap
			y := other_rectangle.y_position + other_rectangle.height - (other_rectangle_text.height + margin + margin)
			fixed.set_item_position (other_rectangle_text, x, y)
		end

	position_overlapped_rectangle
			-- Position the `overlapped_rectangle' relative to `rectangle'
			-- (i.e. show the overlapped area)
		local
			x, y, h, w: INTEGER
			gap: INTEGER
		do
			gap := 4
				-- Position the `overlapped_rectangle'
			x := other_rectangle.x_position
			y := other_rectangle.y_position
			w := rectangle.width - rectangle.width // overlap_ratio
			h := rectangle.height - rectangle.height // overlap_ratio
			fixed.set_item_position (overlapped_rectangle, x, y)
			fixed.set_item_size (overlapped_rectangle, w, h)
				-- Position the text
			x := overlapped_rectangle.x_position + gap
			y := overlapped_rectangle.y_position + gap + gap
			fixed.set_item_position (overlapped_rectangle_text, x, y)
		end

	add_actions
			-- Add actions to react to events
		do
			background.drop_actions.extend (agent on_drop_color (background, ?))
			rectangle.drop_actions.extend (agent on_drop_color (rectangle, ?))
			other_rectangle.drop_actions.extend (agent on_drop_color (other_rectangle, ?))
				-- Hue spinners wrap
			background_hue_spin.change_actions.extend (agent wrap_spinner (background_hue_spin, ?))
			rectangle_hue_spin.change_actions.extend (agent wrap_spinner (rectangle_hue_spin, ?))
			other_hue_spin.change_actions.extend (agent wrap_spinner (other_hue_spin, ?))
				-- Spinners
			background_hue_spin.change_actions.extend (agent update_background_color)
			background_saturation_spin.change_actions.extend (agent update_background_color)
			background_brightness_spin.change_actions.extend (agent update_background_color)
			rectangle_hue_spin.change_actions.extend (agent update_rectangle_color)
			rectangle_saturation_spin.change_actions.extend (agent update_rectangle_color)
			rectangle_brightness_spin.change_actions.extend (agent update_rectangle_color)
			rectangle_alpha_spin.change_actions.extend (agent update_rectangle_color)
			other_hue_spin.change_actions.extend (agent update_other_color)
			other_saturation_spin.change_actions.extend (agent update_other_color)
			other_brightness_spin.change_actions.extend (agent update_other_color)
			other_alpha_spin.change_actions.extend (agent update_other_color)
		end

feature {NONE} -- Basic operations

	wrap_spinner (a_spinner: EV_SPIN_BUTTON; a_value: INTEGER)
			-- does not work
		do
			if a_spinner.value < 0 then
				a_spinner.set_value ({HSB_COLOR}.max_value)
			elseif a_value >  {HSB_COLOR}.max_value then
				a_spinner.set_value (0)
			end
		end

	on_drop_color (a_rectangle: like rectangle; a_color: EV_COLOR)
			-- React to the drop of a color on `a_rectangle' by
			-- updating the spinner values.
		local
			c: HSB_COLOR
		do
			create c.make_with_rgb (a_color.red, a_color.green, a_color.blue)
			if a_rectangle = background then
				background_hue_spin.set_value (c.hue)
				background_saturation_spin.set_value (c.saturation)
				background_brightness_spin.set_value (c.brightness)
				background_alpha_spin.set_value (c.alpha)
				update_background_color (0)
			elseif a_rectangle = rectangle then
					-- change `color' and spinner values
				rectangle_hue_spin.set_value (c.hue)
				rectangle_saturation_spin.set_value (c.saturation)
				rectangle_brightness_spin.set_value (c.brightness)
				rectangle_alpha_spin.set_value (c.alpha)
				update_rectangle_color (0)
			else
				other_hue_spin.set_value (c.hue)
				other_saturation_spin.set_value (c.saturation)
				other_brightness_spin.set_value (c.brightness)
				other_alpha_spin.set_value (c.alpha)
				update_other_color (0)
			end
		end

	update_background_color (a_value: INTEGER)
			-- Change the `background_color'
			-- Argument `a_value' is not used, but needed to match
			-- signature of `change_actions' for the spin button.
		local
			h, s, b: INTEGER
			ev_col: EV_COLOR
			str: STRING
		do
			h := background_hue_spin.value
			s := background_saturation_spin.value
			b := background_brightness_spin.value
			create background_color.make (h, s, b)
			ev_col := color_to_ev_color (background_color)
			background.set_background_color (ev_col)
			str := "R = " + real_formatter.formatted (ev_col.red).out + "%N%
				%G = " + real_formatter.formatted (ev_col.green).out + "%N%
				%B = " + real_formatter.formatted (ev_col.blue).out + "%N%
				% %N%
				%H = " + int_formatter.formatted (background_color.hue).out + "%N%
				%S = " + int_formatter.formatted (background_color.saturation).out + "%N%
				%B = " + int_formatter.formatted (background_color.brightness).out + "%N%
				%a = " + int_formatter.formatted (background_color.alpha).out
			background_text.set_text (str)
			background_text.set_background_color (color_to_ev_color (background_color))
			background_text.set_foreground_color (color_to_ev_color (background_color.complement))
				-- Need to update the color of the other two rectangles and overlap
			update_rectangle_color (0)
			update_other_color (0)
		end

	update_rectangle_color (a_value: INTEGER)
			-- Change the background for `color'
			-- Argument `a_value' is not used, but needed to match
			-- signature of `change_actions' for the spin button.
		local
			h, s, b, a: INTEGER
			ev_col: EV_COLOR
			str: STRING
		do
			h := rectangle_hue_spin.value
			s := rectangle_saturation_spin.value
			b := rectangle_brightness_spin.value
			a := rectangle_alpha_spin.value
			rectangle_color.set (h, s, b)
			rectangle_color.set_alpha (a)
			ev_col := color_to_ev_color (rectangle_color.over (background_color))
			rectangle.set_background_color (ev_col)
			str := "R = " + real_formatter.formatted (ev_col.red).out + "%N%
				%G = " + real_formatter.formatted (ev_col.green).out + "%N%
				%B = " + real_formatter.formatted (ev_col.blue).out + "%N%
				% %N%
				%H = " + int_formatter.formatted (rectangle_color.hue).out + "%N%
				%S = " + int_formatter.formatted (rectangle_color.saturation).out + "%N%
				%B = " + int_formatter.formatted (rectangle_color.brightness).out + "%N%
				%a = " + int_formatter.formatted (rectangle_color.alpha).out
			rectangle_text.set_text (str)
			rectangle_text.set_background_color (ev_col)
			rectangle_text.set_foreground_color (color_to_ev_color (rectangle_color.complement))
				-- Update the overlapping region's color
			update_overlap
		end

	update_other_color (a_value: INTEGER)
			-- Change the background for `other_color'
			-- Argument `a_value' is not used, but needed to match
			-- signature of `change_actions' for the spin button.
		local
			h, s, b, a: INTEGER
			ev_col: EV_COLOR
			str: STRING
		do
			h := other_hue_spin.value
			s := other_saturation_spin.value
			b := other_brightness_spin.value
			a := other_alpha_spin.value
			other_rectangle_color.set (h, s, b)
			other_rectangle_color.set_alpha (a)
			ev_col := color_to_ev_color (other_rectangle_color.over (background_color))
			other_rectangle.set_background_color (ev_col)
			str := "R = " + real_formatter.formatted (ev_col.red).out + "%N%
				%G = " + real_formatter.formatted (ev_col.green).out + "%N%
				%B = " + real_formatter.formatted (ev_col.blue).out + "%N%
				% %N%
				%H = " + int_formatter.formatted (other_rectangle_color.hue).out + "%N%
				%S = " + int_formatter.formatted (other_rectangle_color.saturation).out + "%N%
				%B = " + int_formatter.formatted (other_rectangle_color.brightness).out + "%N%
				%a = " + int_formatter.formatted (other_rectangle_color.alpha).out
			other_rectangle_text.set_text (str)
			other_rectangle_text.set_background_color (ev_col)
			other_rectangle_text.set_foreground_color (color_to_ev_color (other_rectangle_color.complement))
				-- Update the overlapping region's color
			update_overlap
		end

	update_overlap
			-- Update the color of the overlapped regions
		local
			ev_col: EV_COLOR
			str: STRING
		do
				-- Calculate color using RGB formula in {HSB_COLOR}.over
			overlapped_rectangle_color := other_rectangle_color.over (rectangle_color.over (background_color))
			ev_col := color_to_ev_color (overlapped_rectangle_color)
			overlapped_rectangle.set_background_color (ev_col)
			str := "R = " + real_formatter.formatted (ev_col.red).out + "%N%
				%G = " + real_formatter.formatted (ev_col.green).out + "%N%
				%B = " + real_formatter.formatted (ev_col.blue).out + "%N%
				% %N%
				%H = " + int_formatter.formatted (overlapped_rectangle_color.hue).out + "%N%
				%S = " + int_formatter.formatted (overlapped_rectangle_color.saturation).out + "%N%
				%B = " + int_formatter.formatted (overlapped_rectangle_color.brightness).out + "%N%
				%a = " + int_formatter.formatted (overlapped_rectangle_color.alpha).out
			overlapped_rectangle_text.set_text (str)
			overlapped_rectangle_text.set_background_color (ev_col)
			overlapped_rectangle_text.set_foreground_color (color_to_ev_color (overlapped_rectangle_color.complement))
--				-- Calculate color using HSB formula in {HSB_COLOR}.`hsb_over'
--			other_overlapped_rectangle_color := other_rectangle_color.hsb_over (rectangle_color)
--			ev_col := color_to_ev_color (other_overlapped_rectangle_color)
--			other_overlapped_rectangle.set_background_color (ev_col)
--			str := "R = " + real_formatter.formatted (ev_col.red).out + "%N%
--				%G = " + real_formatter.formatted (ev_col.green).out + "%N%
--				%B = " + real_formatter.formatted (ev_col.blue).out + "%N%
--				% %N%
--				%H = " + int_formatter.formatted (other_overlapped_rectangle_color.hue).out + "%N%
--				%S = " + int_formatter.formatted (other_overlapped_rectangle_color.saturation).out + "%N%
--				%B = " + int_formatter.formatted (other_overlapped_rectangle_color.brightness).out + "%N%
--				%a = " + int_formatter.formatted (other_overlapped_rectangle_color.alpha).out
--			other_overlapped_rectangle_text.set_text (str)
--			other_overlapped_rectangle_text.set_background_color (ev_col)
--			other_overlapped_rectangle_text.set_foreground_color (color_to_ev_color (overlapped_rectangle_color.complement))
		end

feature {NONE} -- Contract support

	is_in_default_state: BOOLEAN
			-- Is `Current' in its default state?
		do
			Result := true
		end

feature {NONE} -- Implementation

	fixed: EV_FIXED
			-- Placed into Current to control widget placement

	range: INTEGER_INTERVAL
			-- Used to set range for spin buttons
		once
			create Result.make (0, {HSB_COLOR}.max_value)
		end

	hue_range: INTEGER_INTERVAL
			-- Used to set range for hue spin buttons, allowing wrapping
		do
			create Result.make (-1,  {HSB_COLOR}.max_value.to_integer_32 + 1)
		end

	margin: INTEGER = 10
			-- To move controls away from a windodw edge

	size_constant: INTEGER = 100
			-- Used to proportionally position other controls

	rec_width: INTEGER
			-- The default width of the rectangles
		once
			Result := 4 * size_constant
		end

	rec_height: INTEGER
			-- The default height of the rectangles
		once
			Result := 2 * size_constant
		end

	overlap_ratio: INTEGER = 3
			-- One over this value give the amount of overlap between
			-- the `rectangle' and the `other_rectangle'

	background_width: INTEGER
			-- The width of the `background' rectangle
		once
				-- 3 * margin to account for scrollbar
			Result := margin + rec_width + rec_width // overlap_ratio + 3 * margin
		end

	background_height: INTEGER
			-- The height of the `background' rectangle
		once
			Result := margin + rec_height + rec_height // overlap_ratio + margin
				-- Must account for height of the spin controls and labels
			Result := Result + 10 * margin
		end

feature {NONE} -- Implementation

	explain_label: EV_LABEL
			-- Instructions for use of this view

feature {NONE} -- Implementation

	background_color: MUTABLE_HSB_COLOR
			-- The color used for the `background'

	background_text: EV_LABEL
			-- Displays information about the `background_color'

	background: EV_TEXT
			-- Rectangular area serving as background color.

	background_hue_spin: EV_SPIN_BUTTON
			-- Changes the background color

	background_saturation_spin: EV_SPIN_BUTTON
			-- Changes the background color

	background_brightness_spin: EV_SPIN_BUTTON
			-- Changes the background color

	background_alpha_spin: EV_SPIN_BUTTON
			-- Changes the background color

	background_hue_label: EV_LABEL
			-- Label for a `background' spinner control

	background_saturation_label: EV_LABEL
			-- Label for a `background' spinner control

	background_brightness_label: EV_LABEL
			-- Label for a `background' spinner control

	background_alpha_label: EV_LABEL
			-- Label for a `background' spinner control

feature {NONE} -- Implementation

	rectangle: EV_TEXT
			-- Rectangle to display one color blended under the `other_rectangle'

	rectangle_text: EV_LABEL
			-- Displays information about the `rectangle_color'

	rectangle_color: MUTABLE_HSB_COLOR
			-- The color of the first `rectangle'

	rectangle_hue_label: EV_LABEL
			-- "Hue"

	rectangle_saturation_label: EV_LABEL
			-- "Saturation"

	rectangle_brightness_label: EV_LABEL
			-- "Brightness"

	rectangle_alpha_label: EV_LABEL
			-- "Alpha"

	rectangle_hue_spin: EV_SPIN_BUTTON
			-- Used to change the hue of an {HSB_COLOR}

	rectangle_saturation_spin: EV_SPIN_BUTTON
			-- Used to change the saturation of an {HSB_COLOR}

	rectangle_brightness_spin: EV_SPIN_BUTTON
			-- Used to change the brightness of an {HSB_COLOR}

	rectangle_alpha_spin: EV_SPIN_BUTTON
			-- Used to change the `alpha' value of an {HSB_COLOR}

feature {NONE} -- Implementation

	other_rectangle: EV_TEXT
			-- Rectangle to display the other color

	other_rectangle_text: EV_LABEL
			-- Displays information about the `other_rectangle_color'

	other_rectangle_color: MUTABLE_HSB_COLOR
			-- The other color to be placed over `color'

	other_hue_label: EV_LABEL
			-- "Hue"

	other_saturation_label: EV_LABEL
			-- "Saturation"

	other_brightness_label: EV_LABEL
			-- "Brightness"

	other_alpha_label: EV_LABEL
			-- "Alpha"

	other_hue_spin: EV_SPIN_BUTTON
			-- Used to change the hue of an {HSB_COLOR}

	other_saturation_spin: EV_SPIN_BUTTON
			-- Used to change the saturation of an {HSB_COLOR}

	other_brightness_spin: EV_SPIN_BUTTON
			-- Used to change the brightness of an {HSB_COLOR}

	other_alpha_spin: EV_SPIN_BUTTON
			-- Used to change the `alpha' value of an {HSB_COLOR}


feature {NONE} -- Implentation

	overlapped_rectangle: EV_TEXT
			-- Rectangle representing an area of overlap between the
			-- `rectangle' and the `other_rectangle', displaying a
			-- blended color calculated using RGB formula.
			-- The left half of the overlapped region

	overlapped_rectangle_text: EV_LABEL
			-- Displays information about the `other_rectangle_color'

	overlapped_rectangle_color: HSB_COLOR
			-- The color obtained from blending the colors of
			-- the `rectangle' and the `other_rectangle'

feature {NONE} -- Implementation

	real_formatter: FORMAT_DOUBLE
			-- To format numbers
		once
			create Result.make (4, 3)
		end

	int_formatter: FORMAT_INTEGER
			-- To format integers
		once
			create Result.make (3)
		end

end
