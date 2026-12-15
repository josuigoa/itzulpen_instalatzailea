//! # Libui-ng Zig Bindings
//!
//! Bindings to make using libui-ng from zig more pleasant.
//!
//! ## API
//! Function names are meant to match the function names in libui with the `ui` prefix
//! removed. Extern functions are exported under the namespace of the control they are
//! for.

const ui = @This();

pub fn Init(options: *InitData) !void {
    const err = uiInit(&options.options);
    if (err == null) return;
    options.error_string = err;
    return InitError.Other;
}

pub const Uninit = uiUninit;
pub const Main = uiMain;
pub const MainSteps = uiMainSteps;
pub const MainStep = uiMainStep;
pub const Quit = uiQuit;
pub const QueueMain = uiQueueMain;
pub const Timer = uiTimer;
pub const OnShouldQuit = uiOnShouldQuit;
pub const FreeText = uiFreeText;

pub const InitData = struct {
    options: InitOptions,
    error_string: ?[*:0]const u8 = null,

    pub fn get_error(data: *const InitData) [*:0]const u8 {
        std.debug.assert(data.error_string != null);
        return data.error_string.?;
    }

    pub fn free_error(data: *InitData) void {
        const string = data.error_string orelse return;
        uiFreeInitError(string);
    }
};

pub const InitError = error{
    /// This error has not been encoded into a Zig error - check the value
    /// of InitOptions.error_string to check the message returned by libui
    Other,
};

pub const MainStepWait = enum(c_int) {
    blocking = 1,
    nonblocking = 0,
};
pub const MainStepStatus = enum(c_int) {
    finished = 0,
    running = 1,
};

pub const TimerAction = enum(c_int) {
    disarm = 0,
    rearm = 1,
};

pub const QuitAction = enum(c_int) {
    should_not_quit = 0,
    should_quit = 1,
};

pub const ForEach = enum(c_int) {
    Continue = 0,
    Stop = 1,
};

pub const InitOptions = extern struct {
    Size: usize,
};

pub const Stretchy = enum(c_int) {
    stretch = 1,
    dont_stretch = 0,
};

pub fn uiInit(_: *InitOptions) ?[*:0]const u8{return null;}
pub fn uiUninit() void{}
pub fn uiFreeInitError(_: [*:0]const u8) void{}

pub fn uiMain() void{}
pub fn uiMainSteps() void{}
pub fn uiMainStep(_: MainStepWait) MainStepStatus{}
pub fn uiQuit() void{}
pub fn uiQueueMain(_: ?*const fn (?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
pub fn uiTimer(_: c_int, _: ?*const fn (?*anyopaque) callconv(.C) TimerAction, _: ?*anyopaque) void{}
pub fn uiOnShouldQuit(_: ?*const fn (?*anyopaque) callconv(.C) QuitAction, _: ?*anyopaque) void{}
pub fn uiFreeText(_: [*:0]const u8) void{}

pub const Control = extern struct {
    Signature: u32,
    OSSignature: u32,
    TypeSignature: u32,
    _Destroy: ?*const fn (*Control) callconv(.C) void,
    _Handle: ?*const fn (*Control) callconv(.C) usize,
    _Parent: ?*const fn (*Control) callconv(.C) *Control,
    _SetParent: ?*const fn (*Control, *Control) callconv(.C) void,
    _Toplevel: ?*const fn (*Control) callconv(.C) c_int,
    _Visible: ?*const fn (*Control) callconv(.C) c_int,
    _Show: ?*const fn (*Control) callconv(.C) void,
    _Hide: ?*const fn (*Control) callconv(.C) void,
    _Enabled: ?*const fn (*Control) callconv(.C) c_int,
    _Enable: ?*const fn (*Control) callconv(.C) void,
    _Disable: ?*const fn (*Control) callconv(.C) void,

    pub fn uiControlDestroy(_: *Control) void{}
    pub fn uiControlHandle(_: *Control) usize{}
    pub fn uiControlParent(_: *Control) ?*Control{}
    pub fn uiControlSetParent(_: *Control, _: *Control) void{}
    pub fn uiControlToplevel(_: *Control) c_int{}
    pub fn uiControlVisible(_: *Control) c_int{}
    pub fn uiControlShow(_: *Control) void{}
    pub fn uiControlHide(_: *Control) void{}
    pub fn uiControlEnabled(_: *Control) c_int{}
    pub fn uiControlEnable(_: *Control) void{}
    pub fn uiControlDisable(_: *Control) void{}
    pub fn uiAllocControl(_: usize, _: u32, _: u32, _: [*:0]const u8) ?[*]Control{}
    pub fn uiFreeControl(_: *Control) void{}
    pub fn uiControlVerifySetParent(_: *Control, _: ?*Control) void{}
    pub fn uiControlEnabledToUser(_: *Control) c_int{}
    pub fn uiUserBugCannotSetParentOnToplevel(_: [*:0]const u8) void{}

    pub const Destroy = uiControlDestroy;
    pub const Handle = uiControlHandle;
    pub const Parent = uiControlParent;
    pub const SetParent = uiControlSetParent;
    pub const Show = uiControlShow;
    pub const Hide = uiControlHide;
    pub const Enable = uiControlEnable;
    pub const Disable = uiControlDisable;
    pub const Free = uiFreeControl;
    pub const VerifySetParent = uiControlVerifySetParent;

    pub fn Toplevel(c: *Control) bool {
        return uiControlToplevel(c) == 1;
    }
    pub fn Visible(c: *Control) bool {
        return uiControlVisible(c) == 1;
    }
    pub fn Enabled(c: *Control) bool {
        return uiControlEnabled(c) == 1;
    }
    pub fn Alloc(n: usize, OSsig: u32, typesig: u32, typenamestr: [*:0]const u8) ?[*]Control {
        return uiAllocControl(n, OSsig, typesig, typenamestr);
    }
    pub fn EnabledToUser(c: *Control) bool {
        return uiControlEnabledToUser(c) == 1;
    }
};

pub const Window = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiWindowTitle(_: *Window) [*:0]const u8{}
    pub fn uiWindowSetTitle(_: *Window, _: [*:0]const u8) void{}
    pub fn uiWindowPosition(_: *Window, _: *c_int, _: *c_int) void{}
    pub fn uiWindowSetPosition(_: *Window, _: c_int, _: c_int) void{}
    pub fn uiWindowOnPositionChanged(_: *Window, _: ?*const fn (*Window, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiWindowContentSize(_: *Window, _: *c_int, _: *c_int) void{}
    pub fn uiWindowSetContentSize(_: *Window, _: c_int, _: c_int) void{}
    pub fn uiWindowFullscreen(_: *Window) c_int{}
    pub fn uiWindowSetFullscreen(_: *Window, _: c_int) void{}
    pub fn uiWindowOnContentSizeChanged(_: *Window, _: ?*const fn (*Window, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiWindowOnClosing(_: *Window, _: ?*const fn (*Window, ?*anyopaque) callconv(.C) Window.ClosingAction, _: ?*anyopaque) void{}
    pub fn uiWindowOnFocusChanged(_: *Window, _: ?*const fn (*Window, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiWindowFocused(_: *Window) c_int{}
    pub fn uiWindowBorderless(_: *Window) c_int{}
    pub fn uiWindowSetBorderless(_: *Window, _: c_int) void{}
    pub fn uiWindowSetChild(_: *Window, _: *Control) void{}
    pub fn uiWindowMargined(_: *Window) c_int{}
    pub fn uiWindowSetMargined(_: *Window, _: c_int) void{}
    pub fn uiWindowResizeable(_: *Window) c_int{}
    pub fn uiWindowSetResizeable(_: *Window, _: c_int) void{}
    pub fn uiNewWindow(_: [*:0]const u8, _: c_int, _: c_int, _: c_int) ?*Window{return null;}

    pub const Title = uiWindowTitle;
    pub const SetTitle = uiWindowSetTitle;
    pub const SetChild = uiWindowSetChild;

    const Point = struct {
        x: c_int,
        y: c_int,
    };
    pub fn Position(w: *Window) Point {
        var point: Point = .{ .x = 0, .y = 0 };
        uiWindowPosition(w, &point.x, &point.y);
        return point;
    }

    pub fn SetPosition(w: *Window, x: c_int, y: c_int) void {
        uiWindowSetPosition(w, x, y);
    }

    pub const Size = struct {
        width: c_int,
        height: c_int,
    };
    pub fn ContentSize(w: *Window) Size {
        var size: Size = .{ .width = 0, .height = 0 };
        uiWindowContentSize(w, &size.width, &size.height);
        return size;
    }

    pub fn SetContentSize(w: *Window, width: c_int, height: c_int) void {
        uiWindowSetContentSize(w, width, height);
    }

    pub fn Fullscreen(w: *Window) bool {
        return uiWindowFullscreen(w) == 1;
    }

    pub fn SetFullscreen(w: *Window, fullscreen: bool) void {
        uiWindowSetFullscreen(w, @intFromBool(fullscreen));
    }

    pub fn Focused(w: *Window) bool {
        return uiWindowFocused(w) == 1;
    }

    pub fn Borderless(w: *Window) bool {
        return uiWindowBorderless(w) == 1;
    }

    pub fn SetBorderless(w: *Window, borderless: bool) void {
        uiWindowSetBorderless(w, @intFromBool(borderless));
    }

    pub fn Margined(w: *Window) bool {
        uiWindowMargined(w) == 1;
    }

    pub fn SetMargined(w: *Window, margined: bool) void {
        uiWindowSetMargined(w, @intFromBool(margined));
    }

    pub fn Resizeable(w: *Window) bool {
        return uiWindowResizeable(w);
    }

    pub fn SetResizeable(w: *Window, resizeable: bool) void {
        uiWindowSetResizeable(w, @intFromBool(resizeable));
    }

    const HasMenubar = enum(c_int) {
        show_menubar = 0,
        hide_menubar = 1,
    };
    pub fn New(title: [*:0]const u8, width: c_int, height: c_int, hasMenubar: HasMenubar) !*Window {
        const new_window = uiNewWindow(title, width, height, @intFromEnum(hasMenubar));
        if (new_window == null) return error.InitWindow;
        return new_window.?;
    }

    pub fn OnPositionChanged(window: *Window, comptime T: type, comptime f: *const fn (*Window, ?*T) void, userdata: ?*T) void {
        const callback = struct {
            fn callback(window_opt: ?*Window, t_opt: ?*anyopaque) callconv(.C) void {
                const w = window_opt orelse @panic("libui-ng sent null window_opt");
                f(w, @as(?*T, @ptrCast(@alignCast(t_opt))));
            }
        }.callback;
        uiWindowOnPositionChanged(window, callback, userdata);
    }

    pub fn OnContentSizeChanged(window: *Window, comptime T: type, comptime f: *const fn (*Window, ?*T) void, userdata: ?*T) void {
        const callback = struct {
            fn callback(window_opt: ?*Window, t_opt: ?*anyopaque) callconv(.C) void {
                const w = window_opt orelse @panic("libui-ng sent null window_opt");
                f(w, @as(?*T, @ptrCast(@alignCast(t_opt))));
            }
        }.callback;
        uiWindowOnContentSizeChanged(window, callback, userdata);
    }

    pub const ClosingAction = enum(c_int) {
        should_not_close = 0,
        should_close = 1,
    };
    pub fn OnClosing(window: *Window, comptime T: type, comptime f: *const fn (*Window, ?*T) ClosingAction, userdata: ?*T) void {
        const callback = struct {
            fn callback(window_opt: ?*Window, t_opt: ?*anyopaque) callconv(.C) ClosingAction {
                const w = window_opt orelse @panic("libui-ng sent null window_opt");
                return f(w, @as(?*T, @ptrCast(@alignCast(t_opt))));
            }
        }.callback;
        uiWindowOnClosing(window, callback, userdata);
    }

    pub fn OnFocusChanged(window: *Window, comptime T: type, comptime f: *const fn (*Window, ?*T) void, userdata: ?*T) void {
        const callback = struct {
            fn callback(window_opt: ?*Window, t_opt: ?*anyopaque) callconv(.C) void {
                const w = window_opt orelse @panic("libui-ng sent null window_opt");
                f(w, @as(?*T, @ptrCast(@alignCast(t_opt))));
            }
        }.callback;
        uiWindowOnFocusChanged(window, callback, userdata);
    }

    // Dialog boxes
    pub fn uiOpenFile(_: *Window) ?[*:0]const u8{return "";}
    pub fn uiOpenFileWithParams(_: *Window, _: *FileDialogParams) ?[*:0]const u8{return "";}
    pub fn uiOpenFolder(_: *Window) ?[*:0]const u8{return "";}
    pub fn uiOpenFolderWithParams(_: *Window, _: *FileDialogParams) ?[*:0]const u8{return "";}
    pub fn uiSaveFile(_: *Window) ?[*:0]const u8{return "";}
    pub fn uiSaveFileWithParams(_: *Window, _: *FileDialogParams) ?[*:0]const u8{return "";}
    pub fn uiMsgBox(_: *Window, _: [*:0]const u8, _: [*:0]const u8) void{}
    pub fn uiMsgBoxError(_: *Window, _: [*:0]const u8, _: [*:0]const u8) void{}

    pub const OpenFile = uiOpenFile;
    pub const OpenFileWithParams = uiOpenFileWithParams;
    pub const OpenFolder = uiOpenFolder;
    pub const SaveFile = uiSaveFile;
    pub const SaveFileWithParams = uiSaveFileWithParams;
    pub const MsgBox = uiMsgBox;
    pub const MsgBoxError = uiMsgBoxError;
};

pub const Button = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiButtonText(_: *Button) [*:0]const u8{return "";}
    pub fn uiButtonSetText(_: *Button, _: [*:0]const u8) void{}
    pub fn uiButtonOnClicked(_: *Button, _: ?*const fn (*Button, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewButton(_: [*:0]const u8) ?*Button{return null;}

    pub const Text = uiButtonText;
    pub const SetText = uiButtonSetText;

    pub fn OnClicked(self: *Self, comptime T: type, comptime f: *const fn (*Self, ?*T) void, userdata: ?*T) void {
        const callback = struct {
            fn callback(window_opt: ?*Self, t_opt: ?*anyopaque) callconv(.C) void {
                const w = window_opt orelse @panic("libui-ng sent null window_opt");
                const t = @as(?*T, @ptrCast(@alignCast(t_opt))) orelse @panic("libui-ng sent null userdata");
                f(w, t);
            }
        }.callback;
        uiButtonOnClicked(self, callback, userdata);
    }

    pub fn New(text: [*:0]const u8) !*Button {
        const new_button = uiNewButton(text);
        if (new_button == null) return error.InitButton;
        return new_button.?;
    }
};

pub const Box = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiBoxAppend(_: *Box, _: *Control, _: Stretchy) void{}
    pub fn uiBoxNumChildren(_: *Box) c_int{return 0;}
    pub fn uiBoxDelete(_: *Box, _: c_int) void{}
    pub fn uiBoxPadded(_: *Box) c_int{}
    pub fn uiBoxSetPadded(_: *Box, _: c_int) void{}
    pub fn uiNewHorizontalBox() ?*Box{return null;}
    pub fn uiNewVerticalBox() ?*Box{return null;}

    pub const Append = uiBoxAppend;
    pub const NumChildren = uiBoxNumChildren;
    pub const Delete = uiBoxDelete;

    pub fn Padded(b: *Box) bool {
        return uiBoxPadded(b) == 1;
    }

    pub fn SetPadded(b: *Box, padded: bool) void {
        uiBoxSetPadded(b, @intFromBool(padded));
    }

    pub const Orientation = enum {
        Vertical,
        Horizontal,
    };
    pub fn New(orientation: Orientation) !*Box {
        const new_box = switch (orientation) {
            .Vertical => uiNewVerticalBox(),
            .Horizontal => uiNewHorizontalBox(),
        };
        if (new_box == null) return error.InitBox;
        return new_box.?;
    }
};

pub const Checkbox = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiCheckboxText(_: *Checkbox) [*:0]u8{}
    pub fn uiCheckboxSetText(_: *Checkbox, _: [*:0]const u8) void{}
    pub fn uiCheckboxOnToggled(_: *Checkbox, _: ?*const fn (*Checkbox, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiCheckboxChecked(_: *Checkbox) c_int{}
    pub fn uiCheckboxSetChecked(_: *Checkbox, _: c_int) void{}
    pub fn uiNewCheckbox(_: [*:0]const u8) ?*Checkbox{}

    pub const Text = uiCheckboxText;
    pub const SetText = uiCheckboxText;

    pub fn OnToggled(self: *Self, comptime T: type, f: *const fn (*Self, ?*T) void, userdata: ?*T) void {
        const callback = struct {
            fn callback(self_opt: ?*Self, t_opt: ?*anyopaque) callconv(.C) void {
                const s = self_opt orelse @panic("libui-ng sent null checkbox");
                const t = @as(?*T, @ptrCast(@alignCast(t_opt))) orelse @panic("libui-ng sent null userdata");
                f(s, t);
            }
        }.callback;
        uiCheckboxOnToggled(self, callback, userdata);
    }

    pub fn Checked(c: *Checkbox) bool {
        return uiCheckboxChecked(c) == 1;
    }
    pub fn SetChecked(c: *Checkbox, checked: bool) void {
        uiCheckboxSetChecked(c, @intFromBool(checked));
    }

    pub fn New(text: [*:0]const u8) !*Checkbox {
        const new_checkbox = uiNewCheckbox(text);
        if (new_checkbox == null) return error.InitCheckbox;
        return new_checkbox.?;
    }
};

pub const Entry = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiEntryText(_: *Entry) [*:0]u8{return undefined;}
    pub fn uiEntrySetText(_: *Entry, _: [*:0]const u8) void{}
    pub fn uiEntryOnChanged(_: *Entry, _: ?*const fn (*Entry, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiEntryReadOnly(_: *Entry) c_int{return 0;}
    pub fn uiEntrySetReadOnly(_: *Entry, _: c_int) void{}
    pub fn uiNewEntry() ?*Entry{return null;}
    pub fn uiNewPasswordEntry() ?*Entry{return null;}
    pub fn uiNewSearchEntry() ?*Entry{return null;}

    pub const Text = uiEntryText;
    pub const SetText = uiEntrySetText;

    pub fn OnChanged(self: *Self, comptime T: type, comptime f: *const fn (*Self, ?*T) void, userdata: ?*T) void {
        const callback = struct {
            fn callback(window_opt: ?*Self, t_opt: ?*anyopaque) callconv(.C) void {
                const w = window_opt orelse @panic("libui-ng sent null window_opt");
                const t = @as(?*T, @ptrCast(@alignCast(t_opt))) orelse @panic("libui-ng sent null userdata");
                f(w, t);
            }
        }.callback;
        uiEntryOnChanged(self, callback, userdata);
    }

    pub fn ReadOnly(e: *Entry) bool {
        return uiEntryReadOnly(e) == 1;
    }
    pub fn SetReadOnly(e: *Entry, readonly: c_int) void {
        return uiEntrySetReadOnly(e, @intFromBool(readonly));
    }
    pub const Type = enum {
        Entry,
        Password,
        Search,
    };
    pub fn New(t: Type) !*Entry {
        const new_entry = switch (t) {
            .Entry => uiNewEntry(),
            .Password => uiNewPasswordEntry(),
            .Search => uiNewSearchEntry(),
        };
        if (new_entry == null) return error.InitEntry;
        return new_entry.?;
    }
};

pub const Label = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiLabelText(_: *Label) [*:0]u8{}
    pub fn uiLabelSetText(_: *Label, _: [*:0]const u8) void{}
    pub fn uiNewLabel(_: [*:0]const u8) ?*Label{return null;}

    pub const Text = uiLabelText;
    pub const SetText = uiLabelSetText;
    pub fn New(text: [*:0]const u8) !*Label {
        return uiNewLabel(text) orelse error.InitLabel;
    }
};

pub const Tab = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiTabAppend(_: *Tab, _: [*:0]const u8, _: *Control) void{}
    pub fn uiTabInsertAt(_: *Tab, _: [*:0]const u8, _: c_int, _: [*:0]Control) void{}
    pub fn uiTabDelete(_: *Tab, _: c_int) void{}
    pub fn uiTabNumPages(_: *Tab) c_int{}
    pub fn uiTabMargined(_: *Tab, _: c_int) c_int{}
    pub fn uiTabSetMargined(_: *Tab, _: c_int, _: c_int) void{}
    pub fn uiNewTab() ?*Tab{}

    pub const Append = uiTabAppend;
    pub const InsertAt = uiTabInsertAt;
    pub const Delete = uiTabDelete;
    pub const NumPages = uiTabNumPages;

    pub fn Margined(t: *Tab, index: c_int) bool {
        return uiTabMargined(t, index) == 1;
    }
    pub fn SetMargined(t: *Tab, index: c_int, margined: bool) void {
        return uiTabSetMargined(t, index, @intFromBool(margined));
    }
    pub fn New() !*Tab {
        return uiNewTab() orelse error.InitTab;
    }
};

pub const Group = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiGroupTitle(_: *Group) [*:0]u8{}
    pub fn uiGroupSetTitle(_: *Group, _: [*:0]const u8) void{}
    pub fn uiGroupSetChild(_: *Group, _: *Control) void{}
    pub fn uiGroupMargined(_: *Group) c_int{}
    pub fn uiGroupSetMargined(_: *Group, _: c_int) void{}
    pub fn uiNewGroup(_: [*:0]const u8) ?*Group{}

    pub const Title = uiGroupTitle;
    pub const SetTitle = uiGroupSetTitle;
    pub const SetChild = uiGroupSetChild;
    pub fn Margined(g: *Group) bool {
        return uiGroupMargined(g) == 1;
    }
    pub fn SetMargined(g: *Group, margined: bool) void {
        uiGroupSetMargined(g, margined);
    }
    pub fn New(title: [*:0]const u8) !*Group {
        return uiNewGroup(title) orelse error.InitGroup;
    }
};

pub const Spinbox = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiSpinboxValue(_: *Spinbox) c_int{}
    pub fn uiSpinboxValueDouble(_: *Spinbox) f64{}
    pub fn uiSpinboxSetValue(_: *Spinbox, _: c_int) void{}
    pub fn uiSpinboxSetValueDouble(_: *Spinbox, _: f64) void{}
    pub fn uiSpinboxOnChanged(_: *Spinbox, _: ?*const fn (?*Spinbox, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewSpinbox(_: c_int, _: c_int) ?*Spinbox{}
    pub fn uiNewSpinboxDouble(_: f64, _: f64, _: c_int) ?*Spinbox{}

    pub const Value = uiSpinboxValue;
    pub const ValueDouble = uiSpinboxValueDouble;
    pub const SetValue = uiSpinboxSetValue;
    pub const SetValueDouble = uiSpinboxSetValueDouble;
    pub const OnChanged = uiSpinboxOnChanged;
    pub const Type = union(enum) {
        Integer: struct { mi_: c_int, max: c_int },
        Double: struct { mi_: f64, max: f64, precisio_: c_int },
    };
    pub fn New(t: Type) !*Spinbox {
        return switch (t) {
            .Integer => |int| uiNewSpinbox(int.min, int.max),
            .Double => |double| uiNewSpinboxDouble(double.min, double.max, double.precision),
        } orelse error.InitSpinbox;
    }
};

pub const Slider = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiSliderValue(_: *Slider) c_int{}
    pub fn uiSliderSetValue(_: *Slider, _: c_int) void{}
    pub fn uiSliderHasToolTip(_: *Slider) c_int{}
    pub fn uiSliderSetHasToolTip(_: *Slider, _: c_int) void{}
    pub fn uiSliderOnChanged(_: *Slider, _: ?*const fn (*Slider, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiSliderOnReleased(_: *Slider, _: ?*const fn (*Slider, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiSliderSetRange(_: *Slider, _: c_int, _: c_int) void{}
    pub fn uiNewSlider(_: c_int, _: c_int) ?*Slider{}

    pub const Value = uiSliderValue;
    pub const SetValue = uiSliderSetValue;
    pub fn HasToolTip(s: *Slider) bool {
        return uiSliderHasToolTip(s) == 1;
    }
    pub fn SetHasToolTip(s: *Slider, hasToolTip: bool) void {
        uiSliderSetHasToolTip(s, @intFromBool(hasToolTip));
    }
    pub const OnChanged = uiSliderOnChanged;
    pub const OnReleased = uiSliderOnReleased;
    pub const SetRange = uiSliderSetRange;
    pub fn New(min: c_int, max: c_int) !*Slider {
        return uiNewSlider(min, max) orelse error.InitSlider;
    }
};

pub const ProgressBar = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiProgressBarValue(_: *ProgressBar) c_int{}
    pub fn uiProgressBarSetValue(_: *ProgressBar, _: c_int) void{}
    pub fn uiNewProgressBar() ?*ProgressBar{}

    pub const Value = uiProgressBarValue;
    pub const SetValue = uiProgressBarSetValue;
    pub fn New() !*ProgressBar {
        return uiNewProgressBar() orelse error.InitProgressBar;
    }
};

pub const Separator = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiNewHorizontalSeparator() ?*Separator{}
    pub fn uiNewVerticalSeparator() ?*Separator{}

    pub const Type = enum {
        Horizontal,
        Vertical,
    };
    pub fn New(t: Type) !*Separator {
        return switch (t) {
            .Horizontal => uiNewHorizontalSeparator(),
            .Vertical => uiNewVerticalSeparator(),
        } orelse error.InitSeparator;
    }
};

pub const Combobox = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiComboboxAppend(_: *Combobox, _: [*:0]const u8) void{}
    pub fn uiComboboxInsertAt(_: *Combobox, _: c_int, _: [*:0]const u8) void{}
    pub fn uiComboboxDelete(_: *Combobox, _: c_int) void{}
    pub fn uiComboboxClear(_: *Combobox) void{}
    pub fn uiComboboxNumItems(_: *Combobox) c_int{return 0;}
    pub fn uiComboboxSelected(_: *Combobox) c_int{return 0;}
    pub fn uiComboboxSetSelected(_: *Combobox, _: c_int) void{}
    pub fn uiComboboxOnSelected(_: *Combobox, _: ?*const fn (?*Combobox, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewCombobox() ?*Combobox{return null;}

    pub const Append = uiComboboxAppend;
    pub const InsertAt = uiComboboxInsertAt;
    pub const Delete = uiComboboxDelete;
    pub const Clear = uiComboboxClear;
    pub const NumItems = uiComboboxNumItems;
    pub const Selected = uiComboboxSelected;
    pub const SetSelected = uiComboboxSetSelected;
    pub const OnSelected = uiComboboxOnSelected;
    pub fn New() !*Combobox {
        return uiNewCombobox() orelse error.InitCombobox;
    }
};

pub const EditableCombobox = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiEditableComboboxAppend(_: *EditableCombobox, _: [*:0]const u8) void{}
    pub fn uiEditableComboboxText(_: *EditableCombobox) [*:0]const u8{}
    pub fn uiEditableComboboxSetText(_: *EditableCombobox, _: [*:0]const u8) void{}
    pub fn uiEditableComboboxOnChanged(_: *EditableCombobox, _: ?*const fn (?*EditableCombobox, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewEditableCombobox() ?*EditableCombobox{}

    pub const Append = uiEditableComboboxAppend;
    pub const Text = uiEditableComboboxText;
    pub const SetText = uiEditableComboboxSetText;
    pub const OnChanged = uiEditableComboboxOnChanged;
    pub fn New() !*EditableCombobox {
        return uiNewEditableCombobox() orelse error.InitEditableCombobox;
    }
};

pub const RadioButtons = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiRadioButtonsAppend(_: *RadioButtons, _: [*:0]const u8) void{}
    pub fn uiRadioButtonsSelected(_: *RadioButtons) c_int{}
    pub fn uiRadioButtonsSetSelected(_: *RadioButtons, _: c_int) void{}
    pub fn uiRadioButtonsOnSelected(_: *RadioButtons, _: ?*const fn (?*RadioButtons, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewRadioButtons() ?*RadioButtons{}

    pub const Append = uiRadioButtonsAppend;
    pub const Selected = uiRadioButtonsSelected;
    pub const SetSelected = uiRadioButtonsSetSelected;
    pub const OnSelected = uiRadioButtonsOnSelected;
    pub fn New() !*RadioButtons {
        return uiNewRadioButtons() orelse error.InitRadioButtons;
    }
};

pub const struct_tm = opaque {};
pub const tm = struct_tm;

pub const DateTimePicker = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiDateTimePickerTime(_: *DateTimePicker, _: *struct_tm) void{}
    pub fn uiDateTimePickerSetTime(_: *DateTimePicker, _: *const struct_tm) void{}
    pub fn uiDateTimePickerOnChanged(_: *DateTimePicker, _: ?*const fn (?*DateTimePicker, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewDateTimePicker() ?*DateTimePicker{}
    pub fn uiNewDatePicker() ?*DateTimePicker{}
    pub fn uiNewTimePicker() ?*DateTimePicker{}

    pub const Time = uiDateTimePickerTime;
    pub const SetTime = uiDateTimePickerSetTime;
    pub const OnChanged = uiDateTimePickerOnChanged;
    pub const Type = enum {
        DateTime,
        Date,
        Time,
    };
    pub fn New(t: Type) !*DateTimePicker {
        return switch (t) {
            .DateTime => uiNewDateTimePicker(),
            .Date => uiNewDatePicker(),
            .Time => uiNewTimePicker(),
        } orelse error.InitDateTimePicker;
    }
};

pub const MultilineEntry = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiMultilineEntryText(_: *MultilineEntry) [*:0]const u8{}
    pub fn uiMultilineEntrySetText(_: *MultilineEntry, _: [*:0]const u8) void{}
    pub fn uiMultilineEntryAppend(_: *MultilineEntry, _: [*:0]const u8) void{}
    pub fn uiMultilineEntryOnChanged(_: *MultilineEntry, _: ?*const fn (?*MultilineEntry, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiMultilineEntryReadOnly(_: *MultilineEntry) c_int{}
    pub fn uiMultilineEntrySetReadOnly(_: *MultilineEntry, _: c_int) void{}
    pub fn uiNewMultilineEntry() ?*MultilineEntry{}
    pub fn uiNewNonWrappingMultilineEntry() ?*MultilineEntry{}

    pub const Text = uiMultilineEntryText;
    pub const SetText = uiMultilineEntrySetText;
    pub const Append = uiMultilineEntryAppend;
    pub const OnChanged = uiMultilineEntryOnChanged;
    pub fn ReadOnly(e: *MultilineEntry) bool {
        return uiMultilineEntryReadOnly(e) == 1;
    }
    pub fn SetReadOnly(e: *MultilineEntry, readonly: bool) void {
        return uiMultilineEntrySetReadOnly(e, @intFromBool(readonly));
    }
    pub const Type = enum {
        Wrapping,
        NonWrapping,
    };
    pub fn New(t: Type) !*MultilineEntry {
        return switch (t) {
            .Wrapping => uiNewMultilineEntry(),
            .NonWrapping => uiNewNonWrappingMultilineEntry(),
        } orelse error.InitMultilineEntry;
    }
};

pub const MenuItem = opaque {
    pub fn uiMenuItemEnable(_: *MenuItem) void{}
    pub fn uiMenuItemDisable(_: *MenuItem) void{}
    pub fn uiMenuItemOnClicked(_: *MenuItem, _: ?*const fn (?*MenuItem, ?*Window, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiMenuItemChecked(_: *MenuItem) c_int{}
    pub fn uiMenuItemSetChecked(_: *MenuItem, _: c_int) void{}

    pub const Enable = uiMenuItemEnable;
    pub const Disable = uiMenuItemDisable;
    pub const OnClicked = uiMenuItemOnClicked;
    pub fn Checked(m: *MenuItem) bool {
        return uiMenuItemChecked(m) == 1;
    }
    pub fn SetChecked(m: *MenuItem, checked: bool) void {
        return uiMenuItemSetChecked(m, @intFromBool(checked));
    }
};

pub const Menu = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiMenuAppendItem(_: *Menu, _: [*:0]const u8) ?*MenuItem{}
    pub fn uiMenuAppendCheckItem(_: *Menu, _: [*:0]const u8) ?*MenuItem{}
    pub fn uiMenuAppendQuitItem(_: *Menu) ?*MenuItem{}
    pub fn uiMenuAppendPreferencesItem(_: *Menu) ?*MenuItem{}
    pub fn uiMenuAppendAboutItem(_: *Menu) ?*MenuItem{}
    pub fn uiMenuAppendSeparator(_: *Menu) void{}
    pub fn uiNewMenu(_: [*:0]const u8) ?*Menu{}

    pub fn AppendItem(m: *Menu, name: [*:0]const u8) !*MenuItem {
        return uiMenuAppendItem(m, name) orelse error.InitMenuItem;
    }
    pub fn AppendCheckItem(m: *Menu, name: [*:0]const u8) !*MenuItem {
        return uiMenuAppendCheckItem(m, name) orelse error.InitMenuItem;
    }
    pub fn AppendQuitItem(m: *Menu) !*MenuItem {
        return uiMenuAppendQuitItem(m) orelse error.InitMenuItem;
    }
    pub fn AppendPreferencesItem(m: *Menu) !*MenuItem {
        return uiMenuAppendPreferencesItem(m) orelse error.InitMenuItem;
    }
    pub fn AppendAboutItem(m: *Menu) !*MenuItem {
        return uiMenuAppendAboutItem(m) orelse error.InitMenuItem;
    }
    pub const AppendSeparator = uiMenuAppendSeparator;
    pub fn New(name: [*:0]const u8) !*Menu {
        return uiNewMenu(name) orelse error.InitMenu;
    }
};

pub const FileDialogParams = extern struct {
    pub const Filter = extern struct {
        name: [*:0]const u8,
        patternCount: usize,
        patterns: *[*:0]const u8,
    };
    defaultPath: ?[*:0]const u8,
    defaultName: ?[*:0]const u8,
    filterCount: usize,
    filters: ?[*]const Filter,
};

pub const Area = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiAreaSetSize(_: *Area, _: c_int, _: c_int) void{}
    pub fn uiAreaQueueRedrawAll(_: *Area) void{}
    pub fn uiAreaScrollTo(_: *Area, _: f64, _: f64, _: f64, _: f64) void{}
    pub fn uiAreaBeginUserWindowMove(_: *Area) void{}
    pub fn uiAreaBeginUserWindowResize(_: *Area, _: Area.WindowResizeEdge) void{}

    pub const SetSize = uiAreaSetSize;
    pub const QueueRedrawAll = uiAreaQueueRedrawAll;
    pub const ScrollTo = uiAreaScrollTo;
    pub const BeginUserWindowMove = uiAreaBeginUserWindowMove;
    pub const WindowResizeEdge = enum(c_int) {
        Left = 0,
        Top = 1,
        Right = 2,
        Bottom = 3,
        TopLeft = 4,
        TopRight = 5,
        BottomLeft = 6,
        BottomRight = 6,
    };
    pub const BeginUserWindowResize = uiAreaBeginUserWindowResize;

    pub const Modifiers = packed struct(c_uint) {
        Ctrl: bool,
        Alt: bool,
        Shift: bool,
        Super: bool,
        _unused: u28,
    };
    pub const MouseEvent = extern struct {
        x: f64,
        y: f64,
        AreaWidth: f64,
        AreaHeight: f64,
        Dow_: c_int,
        Up: c_int,
        Count: c_int,
        Modifiers: Modifiers,
        Held1To64: u64,
    };
    pub const KeyEvent = extern struct {
        Key: u8,
        ExtKey: ExtKey,
        Modifier: Modifiers,
        Modifiers: Modifiers,
        Up: c_int,

        pub const ExtKey = enum(c_int) {
            Escape = 1,
            Insert = 2,
            Delete = 3,
            Home = 4,
            End = 5,
            PageUp = 6,
            PageDown = 7,
            Up = 8,
            Down = 9,
            Left = 10,
            Right = 11,
            F1 = 12,
            F2 = 13,
            F3 = 14,
            F4 = 15,
            F5 = 16,
            F6 = 17,
            F7 = 18,
            F8 = 19,
            F9 = 20,
            F10 = 21,
            F11 = 22,
            F12 = 23,
            N0 = 24,
            N1 = 25,
            N2 = 26,
            N3 = 27,
            N4 = 28,
            N5 = 29,
            N6 = 30,
            N7 = 31,
            N8 = 32,
            N9 = 33,
            NDot = 34,
            NEnter = 35,
            NAdd = 36,
            NSubtract = 37,
            NMultiply = 38,
            NDivide = 39,
        };
    };

    pub const Handler = extern struct {
        Draw: *const fn (*Handler, *Area, *Draw.Params) callconv(.C) void,
        MouseEvent: *const fn (*Handler, *Area, *MouseEvent) callconv(.C) void,
        MouseCrossed: *const fn (*Handler, *Area, c_int) callconv(.C) void,
        DragBroke_: *const fn (*Handler, *Area) callconv(.C) void,
        KeyEvent: *const fn (*Handler, *Area, *KeyEvent) callconv(.C) c_int,

        pub fn uiNewArea(_: *Area.Handler) ?*Area{}
        pub fn uiNewScrollingArea(_: *Area.Handler, _: c_int, _: c_int) ?*Area{}

        pub const Type = union(enum) {
            Area,
            Scrolling: struct {
                width: c_int,
                height: c_int,
            },
        };
        pub fn New(handler: *Handler, t: Type) !*Area {
            return switch (t) {
                .Area => uiNewArea(handler),
                .Scrolling => |params| uiNewScrollingArea(handler, params.width, params.height),
            } orelse error.InitArea;
        }
    };

    pub const Draw = opaque {
        pub const Context = opaque {
            pub fn uiDrawStroke(_: *Area.Draw.Context, _: *Area.Draw.Path, _: *Area.Draw.Path.Brush, _: *Area.Draw.Path.StrokeParams) void{}
            pub fn uiDrawFill(_: *Area.Draw.Context, _: *Area.Draw.Path, _: *Area.Draw.Path.Brush) void{}
            pub fn uiDrawText(_: *Area.Draw.Context, _: *Area.Draw.TextLayout, _: f64, _: f64) void{}

            pub const Stroke = uiDrawStroke;
            pub const Fill = uiDrawStroke;
            pub const Text = uiDrawStroke;
        };
        pub const Params = extern struct {
            Context: ?*Context,
            AreaWidth: f64,
            AreaHeight: f64,
            ClipX: f64,
            ClipY: f64,
            ClipWidth: f64,
            ClipHeight: f64,
        };

        pub const Path = opaque {
            pub const FillMode = enum(c_int) {
                Winding = 0,
                Alternate = 1,
            };

            pub fn uiDrawNewPath(_: Area.Draw.Path.FillMode) ?*Area.Draw.Path{}
            pub fn uiDrawFreePath(_: *Area.Draw.Path) void{}
            pub fn uiDrawPathNewFigure(_: *Area.Draw.Path, _: f64, _: f64) void{}
            pub fn uiDrawPathNewFigureWithArc(_: *Area.Draw.Path, _: f64, _: f64, _: f64, _: f64, _: f64, _: c_int) void{}
            pub fn uiDrawPathLineTo(_: *Area.Draw.Path, _: f64, _: f64) void{}
            pub fn uiDrawPathArcTo(_: *Area.Draw.Path, _: f64, _: f64, _: f64, _: f64, _: f64, _: c_int) void{}
            pub fn uiDrawPathBezierTo(_: *Area.Draw.Path, _: f64, _: f64, _: f64, _: f64, _: f64, _: f64) void{}
            pub fn uiDrawPathCloseFigure(_: *Area.Draw.Path) void{}
            pub fn uiDrawPathAddRectangle(_: *Area.Draw.Path, _: f64, _: f64, _: f64, _: f64) void{}
            pub fn uiDrawPathEnded(_: *Area.Draw.Path) c_int{}
            pub fn uiDrawPathEnd(_: *Area.Draw.Path) void{}
        };

        pub const Brush = extern struct {
            Type: Type,
            R: f64,
            G: f64,
            B: f64,
            A: f64,
            X0: f64,
            Y0: f64,
            X1: f64,
            Y1: f64,
            OuterRadius: f64,
            Stops: *GradientStop,
            NumStops: usize,

            pub const Type = enum(c_int) {
                Solid = 0,
                LinearGradient = 1,
                RadialGradient = 2,
                Image = 3,
            };

            pub const GradientStop = extern struct {
                Pos: f64,
                R: f64,
                G: f64,
                B: f64,
                A: f64,
            };
        };

        pub const DefaultMiterLimit = @as(f64, 10.0);
        pub const StrokeParams = extern struct {
            Cap: LineCap,
            Joi_: LineJoin,
            Thickness: f64,
            MiterLimit: f64 = DefaultMiterLimit,
            Dashes: [*]f64,
            NumDashes: usize,
            DashPhase: f64,

            pub const LineCap = enum(c_int) {
                Flat = 0,
                Round = 1,
                Square = 2,
            };
            pub const LineJoin = enum(c_int) {
                Miter = 0,
                Round = 1,
                Bevel = 2,
            };
        };

        pub const Matrix = extern struct {
            M11: f64,
            M12: f64,
            M21: f64,
            M22: f64,
            M31: f64,
            M32: f64,

            pub fn uiDrawMatrixSetIdentity(_: *Area.Draw.Matrix) void{}
            pub fn uiDrawMatrixTranslate(_: *Area.Draw.Matrix, _: f64, _: f64) void{}
            pub fn uiDrawMatrixScale(_: *Area.Draw.Matrix, _: f64, _: f64, _: f64, _: f64) void{}
            pub fn uiDrawMatrixRotate(_: *Area.Draw.Matrix, _: f64, _: f64, _: f64) void{}
            pub fn uiDrawMatrixSkew(_: *Area.Draw.Matrix, _: f64, _: f64, _: f64, _: f64) void{}
            pub fn uiDrawMatrixMultiply(_: *Area.Draw.Matrix, _: *Area.Draw.Matrix) void{}
            pub fn uiDrawMatrixInvertible(_: *Area.Draw.Matrix) c_int{}
            pub fn uiDrawMatrixInvert(_: *Area.Draw.Matrix) c_int{}
            pub fn uiDrawMatrixTransformPoint(_: *Area.Draw.Matrix, _: *f64, _: *f64) void{}
            pub fn uiDrawMatrixTransformSize(_: *Area.Draw.Matrix, _: *f64, _: *f64) void{}
        };
    };

    pub const TextLayout = opaque {
        pub const Params = extern struct {
            String: ?*AttributedString,
            DefaultFont: *FontDescriptor,
            _: f64,
            Alig_: Align,

            pub const Align = enum(c_int) {
                Left = 0,
                Center = 1,
                Right = 2,
            };
        };

        pub fn uiDrawNewTextLayout(_: *Area.Draw.TextLayout.Params) ?*Area.Draw.TextLayout{}
        pub fn uiDrawFreeTextLayout(_: *Area.Draw.TextLayout) void{}
        pub fn uiDrawTextLayoutExtents(_: *Area.Draw.TextLayout, _: *f64, _: *f64) void{}

        pub const Free = uiDrawFreeTextLayout;
        pub const Size = struct {
            x: f64,
            y: f64,
        };
        pub fn TextLayoutExtents(tl: *TextLayout) Size {
            var size: Size = .{ .x = 0, .y = 0 };
            uiDrawTextLayoutExtents(tl, &size.width, &size.height);
            return size;
        }

        pub fn New(params: *TextLayout.Params) !*TextLayout {
            return uiDrawNewTextLayout(params) orelse error.InitTextLayout;
        }
    };
};

pub const Attribute = opaque {
    pub const Type = enum(c_int) {
        Family = 0,
        Size = 1,
        Weight = 2,
        Italic = 3,
        Stretch = 4,
        Color = 5,
        Background = 6,
        Underline = 7,
        UnderlineColor = 8,
        Features = 9,
    };

    pub const TextWeight = enum(c_uint) {
        Minimum = 0,
        Thin = 100,
        UltraLight = 200,
        Light = 300,
        Book = 350,
        Normal = 400,
        Medium = 500,
        SemiBold = 600,
        Bold = 700,
        UltraBold = 800,
        Heavy = 900,
        UltraHeavy = 950,
        Maximum = 1000,
    };

    pub const TextItalic = enum(c_uint) {
        Normal = 0,
        Oblique = 1,
        Italic = 2,
    };

    pub const TextStretch = enum(c_int) {
        UltraCondensed = 0,
        ExtraCondensed = 1,
        Condensed = 2,
        SemiCondensed = 3,
        Normal = 4,
        SemiExpeanded = 5,
        Expanded = 6,
        ExtraExpanded = 7,
        UltraExpanded = 8,
    };

    pub const UnderlineType = enum(c_int) {
        None = 0,
        Single = 1,
        Double = 2,
        Suggestion = 3,
    };

    pub const UnderlineColorType = enum(c_int) {
        Custom = 0,
        Spelling = 1,
        Grammar = 2,
        Auxiliary = 3,
    };

    pub fn uiFreeAttribute(_: *Attribute) void{}
    pub fn uiAttributeGetType(_: *const Attribute) Area.Draw.Path.Type{}
    pub fn uiNewFamilyAttribute(_: [*:0]const u8) ?*Attribute{}
    pub fn uiAttributeFamily(_: *const Attribute) [*:0]const u8{}
    pub fn uiNewSizeAttribute(_: f64) ?*Attribute{}
    pub fn uiAttributeSize(_: *const Attribute) f64{}

    pub fn uiNewWeightAttribute(_: Attribute.TextWeight) ?*Attribute{}
    pub fn uiAttributeWeight(_: *const Attribute) Attribute.TextWeight{}
    pub fn uiNewItalicAttribute(_: Attribute.TextItalic) ?*Attribute{}
    pub fn uiAttributeItalic(_: *const Attribute) Attribute.TextItalic{}
    pub fn uiNewStretchAttribute(_: Attribute.TextStretch) ?*Attribute{}
    pub fn uiAttributeStretch(_: *const Attribute) Attribute.TextStretch{}
    pub fn uiNewColorAttribute(_: f64, _: f64, _: f64, _: f64) ?*Attribute{}
    pub fn uiAttributeColor(_: *const Attribute, _: *f64, _: *f64, _: *f64, _: *f64) void{}
    pub fn uiNewBackgroundAttribute(_: f64, _: f64, _: f64, _: f64) ?*Attribute{}
    pub fn uiNewUnderlineAttribute(_: Attribute.Underline) ?*Attribute{}
    pub fn uiAttributeUnderline(_: *const Attribute) Attribute.Underline{}
    pub fn uiNewUnderlineColorAttribute(_: Attribute.UnderlineColor, _: f64, _: f64, _: f64, _: f64) ?*Attribute{}
    pub fn uiAttributeUnderlineColor(_: *const Attribute, _: *Attribute.UnderlineColor, _: *f64, _: *f64, _: *f64, _: *f64) void{}
    pub fn uiAttributeFeatures(_: *const Attribute) ?*const OpenTypeFeatures{}

    pub const Free = uiFreeAttribute;
    pub const GetType = uiAttributeGetType;
    const TypeOptions = union(Type) {
        Family: [*:0]const u8,
        Size: f64,
        Weight: TextWeight,
        Itali_: TextItalic,
        Stretch: TextStretch,
        Color: struct { r: f64, g: f64, b: f64, _: f64 },
        Background: struct { r: f64, g: f64, b: f64, _: f64 },
        UnderlineType: UnderlineType,
        UnderlineColorType: struct { t: UnderlineColor, r: f64, g: f64, b: f64, _: f64 },
        Features,
    };
    pub fn New(t: Type) !*Attribute {
        return switch (t) {
            .Family => |family| uiNewFamilyAttribute(family),
            .Size => |size| uiNewSizeAttribute(size),
            .Weight => |weight| uiNewWeightAttribute(weight),
            .Italic => |italic| uiNewItalicAttribute(italic),
            .Stretch => |stretch| uiNewStretchAttribute(stretch),
            .Color => |color| uiNewColorAttribute(color.r, color.g, color.b, color.a),
            .Background => |background| uiNewBackgroundAttribute(background.r, background.g, background.b, background.a),
            .UnderlineType => |underline| uiNewUnderlineAttribute(underline),
            .UnderlineColorType => |underline_color| uiNewUnderlineColorAttribute(underline_color.t, underline_color.r, underline_color.g, underline_color.b, underline_color.a),
            .Features => return error.InitFeaturesAttribute, // This attribute type cannot be constructed
        } orelse error.InitAttribute;
    }
    pub const Family = uiAttributeFamily;
    pub const Size = uiAttributeSize;
    pub const Weight = uiAttributeWeight;
    pub const Italic = uiAttributeItalic;
    pub const Stretch = uiAttributeStretch;
    pub const Color = uiAttributeColor;
    pub const Underline = uiAttributeUnderline;
    pub const UnderlineColor = uiAttributeUnderlineColor;
    pub const Features = uiAttributeFeatures;
};

pub const OpenTypeFeatures = opaque {
    pub const ForEachFunc = *const fn (*const OpenTypeFeatures, u8, u8, u8, u8, u32, ?*anyopaque) callconv(.C) ui.ForEach;
    pub fn New() !*OpenTypeFeatures {
        return uiNewOpenTypeFeatures() orelse error.InitOpenTypeFeatures;
    }

    pub fn uiNewOpenTypeFeatures() ?*OpenTypeFeatures{}
    pub fn uiFreeOpenTypeFeatures(_: *OpenTypeFeatures) void{}
    pub fn uiOpenTypeFeaturesClone(_: *const OpenTypeFeatures) ?*OpenTypeFeatures{}
    pub fn uiOpenTypeFeaturesAdd(_: *OpenTypeFeatures, _: u8, _: u8, _: u8, _: u8, _: u32) void{}
    pub fn uiOpenTypeFeaturesRemove(_: *OpenTypeFeatures, _: u8, _: u8, _: u8, _: u8) void{}
    pub fn uiOpenTypeFeaturesGet(_: *const OpenTypeFeatures, _: u8, _: u8, _: u8, _: u8, _: *u32) c_int{}
    pub fn uiOpenTypeFeaturesForEach(_: *const OpenTypeFeatures, _: OpenTypeFeatures.ForEachFunc, _: ?*anyopaque) void{}
    pub fn uiNewFeaturesAttribute(_: *const OpenTypeFeatures) ?*Attribute{}

    pub const Free = uiFreeOpenTypeFeatures;
    pub const Clone = uiOpenTypeFeaturesClone;
    pub const Add = uiOpenTypeFeaturesAdd;
    pub const Remove = uiOpenTypeFeaturesRemove;
    pub const Get = uiOpenTypeFeaturesGet;
    pub const ForEach = uiOpenTypeFeaturesForEach;
    pub fn NewAttribute(otf: *const OpenTypeFeatures) !*Attribute {
        return uiNewFeaturesAttribute(otf) orelse error.InitAttribute;
    }
};

pub const AttributedString = opaque {
    pub const ForEachAttributeFunc = *const fn (*const AttributedString, *const Attribute, usize, usize, ?*anyopaque) callconv(.C) ui.ForEach;
    pub fn New() !*AttributedString {
        return uiNewAttributedString() orelse error.InitAttributedString;
    }

    pub fn uiNewAttributedString(_: [*:0]const u8) ?*AttributedString{}
    pub fn uiFreeAttributedString(_: *AttributedString) void{}
    pub fn uiAttributedStringString(_: *const AttributedString) [*:0]const u8{}
    pub fn uiAttributedStringLen(_: *const AttributedString) usize{}
    pub fn uiAttributedStringAppendUnattributed(_: *AttributedString, _: [*:0]const u8) void{}
    pub fn uiAttributedStringInsertAtUnattributed(_: *AttributedString, _: [*:0]const u8, _: usize) void{}
    pub fn uiAttributedStringDelete(_: *AttributedString, _: usize, _: usize) void{}
    pub fn uiAttributedStringSetAttribute(_: *AttributedString, _: ?*Attribute, _: usize, _: usize) void{}
    pub fn uiAttributedStringForEachAttribute(_: *const AttributedString, _: AttributedString.ForEachAttributeFunc, _: ?*anyopaque) void{}
    pub fn uiAttributedStringNumGraphemes(_: *AttributedString) usize{}
    pub fn uiAttributedStringByteIndexToGrapheme(_: *AttributedString, _: usize) usize{}
    pub fn uiAttributedStringGraphemeToByteIndex(_: *AttributedString, _: usize) usize{}

    pub const Free = uiFreeAttributedString;
    pub const String = uiAttributedStringString;
    pub const AppendUnattributed = uiAttributedStringAppendUnattributed;
    pub const InsertAtUnattributed = uiAttributedStringInsertAtUnattributed;
    pub const Delete = uiAttributedStringDelete;
    pub const SetAttribute = uiAttributedStringSetAttribute;
    pub const ForEachAttribute = uiAttributedStringForEachAttribute;
    pub const NumGraphemes = uiAttributedStringNumGraphemes;
    pub const ByteIndexToGrapheme = uiAttributedStringByteIndexToGrapheme;
    pub const GraphemeToByteIndex = uiAttributedStringGraphemeToByteIndex;
};

pub const FontDescriptor = extern struct {
    Family: *u8,
    Size: f64,
    Weight: Attribute.TextWeight,
    Itali_: Attribute.TextItalic,
    Stretch: Attribute.TextStretch,

    pub fn uiLoadControlFont(_: *FontDescriptor) void{}
    pub fn uiFreeFontDescriptor(_: *FontDescriptor) void{}

    pub const LoadControlFont = uiLoadControlFont;
    pub const Free = uiFreeFontDescriptor;
};

pub const FontButton = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiFontButtonFont(_: *FontButton, _: *FontDescriptor) void{}
    pub fn uiFontButtonOnChanged(_: *FontButton, _: ?*const fn (?*FontButton, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewFontButton() ?*FontButton{}
    pub fn uiFreeFontButtonFont(_: *FontDescriptor) void{}

    pub const Font = uiFontButtonFont;
    pub const OnChanged = uiFontButtonOnChanged;
    pub fn New() !*FontButton {
        return uiNewFontButton() orelse error.InitFontButton;
    }
    pub const FreeFont = uiFreeFontButtonFont;
};

pub const ColorButton = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiColorButtonColor(_: *ColorButton, _: *f64, _: *f64, _: *f64, _: *f64) void{}
    pub fn uiColorButtonSetColor(_: *ColorButton, _: f64, _: f64, _: f64, _: f64) void{}
    pub fn uiColorButtonOnChanged(_: *ColorButton, _: ?*const fn (?*ColorButton, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiNewColorButton() ?*ColorButton{}

    pub const Color = uiColorButtonColor;
    pub const SetColor = uiColorButtonSetColor;
    pub const OnChanged = uiColorButtonOnChanged;
    pub fn New() !*ColorButton {
        return uiNewColorButton() orelse error.InitColorButton;
    }
};

pub const Form = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }

    pub fn uiFormAppend(_: *Form, _: [*:0]const u8, _: *Control, _: Stretchy) void{}
    pub fn uiFormNumChildren(_: *Form) c_int{}
    pub fn uiFormDelete(_: *Form, _: c_int) void{}
    pub fn uiFormPadded(_: *Form) c_int{}
    pub fn uiFormSetPadded(_: *Form, _: c_int) void{}
    pub fn uiNewForm() ?*Form{}

    pub const Append = uiFormAppend;
    pub const NumChildren = uiFormNumChildren;
    pub const Delete = uiFormDelete;
    pub fn Padded(f: *Form) bool {
        return uiFormPadded(f) == 1;
    }
    pub fn SetPadded(f: *Form, padded: bool) void {
        uiFormSetPadded(f, @intFromBool(padded));
    }
    pub fn New() !*Form {
        return uiNewForm() orelse return error.InitForm;
    }
};

pub const Grid = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }
    pub const Align = enum(c_int) {
        Fill = 0,
        Start = 1,
        Center = 2,
        End = 3,
    };

    pub const At = enum(c_int) {
        Leading = 0,
        Top = 1,
        Trailing = 2,
        Bottom = 3,
    };

    pub fn uiGridAppend(_: *Grid, _: ?*Control, _: c_int, _: c_int, _: c_int, _: c_int, _: c_int, _: Grid.Align, _: c_int, _: Grid.Align) void{}
    pub fn uiGridInsertAt(_: *Grid, _: ?*Control, _: *Control, _: Grid.At, _: c_int, _: c_int, _: c_int, _: Grid.Align, _: c_int, _: Grid.Align) void{}
    pub fn uiGridPadded(_: *Grid) c_int{}
    pub fn uiGridSetPadded(_: *Grid, _: c_int) void{}
    pub fn uiNewGrid() ?*Grid{}

    pub const Append = uiGridAppend;
    pub const InsertAt = uiGridInsertAt;
    pub fn Padded(g: *Grid) bool {
        return uiGridPadded(g) == 1;
    }
    pub fn SetPadded(g: *Grid, padded: bool) void {
        uiGridSetPadded(g, @intFromBool(padded));
    }
    pub fn New() !*Grid {
        const new_grid = uiNewGrid();
        if (new_grid == null) return error.InitGrid;
        return new_grid.?;
    }
};

/// Contains an image to be used as a TableValue. Not derived from Control.
pub const Image = opaque {
    pub fn uiNewImage(_: f64, _: f64) ?*ui.Image{}
    pub fn uiFreeImage(_: *ui.Image) void{}
    pub fn uiImageAppend(_: *ui.Image, _: ?*anyopaque, _: c_int, _: c_int, _: c_int) void{}

    pub const Append = uiImageAppend;
    pub fn New(width: f64, height: f64) !*ui.Image {
        return uiNewImage(width, height) orelse return error.InitImage;
    }
    pub const Free = uiFreeImage;
};

pub const Table = opaque {
    const Self = @This();
    pub fn as_control(self: *Self) *Control {
        return @ptrCast(@alignCast(self));
    }
    pub const Value = opaque {
        pub fn uiFreeTableValue(_: *Table.Value) void{}
        pub fn uiTableValueGetType(_: *const Table.Value) Table.Value.Type{}
        pub fn uiNewTableValueString(_: [*:0]const u8) ?*Table.Value{}
        pub fn uiTableValueString(_: *const Table.Value) [*:0]const u8{}
        pub fn uiNewTableValueImage(_: *ui.Image) ?*Table.Value{}
        pub fn uiTableValueImage(_: *const Table.Value) ?*ui.Image{}
        pub fn uiNewTableValueInt(_: c_int) ?*Table.Value{}
        pub fn uiTableValueInt(_: *const Table.Value) c_int{}
        pub fn uiNewTableValueColor(_: f64, _: f64, _: f64, _: f64) ?*Table.Value{}
        pub fn uiTableValueColor(_: *const Table.Value, _: *f64, _: *f64, _: *f64, _: *f64) void{}

        pub const Type = enum(c_int) {
            String = 0,
            Image = 1,
            Int = 2,
            Color = 3,
        };
        pub const SortIndicator = enum(c_int) {
            None = 0,
            Ascending = 1,
            Descending = 2,
        };
        pub const GetType = uiTableValueGetType;
        pub const TypeParameters = union(Type) {
            String: [*:0]const u8,
            Image: *ui.Image,
            Int: c_int,
            Color: struct { r: f64, g: f64, b: f64, _: f64 },
        };
        pub fn New(t: TypeParameters) !*Value {
            return switch (t) {
                .String => |string| uiNewTableValueString(string),
                .Image => |image| uiNewTableValueImage(image),
                .Int => |int| uiNewTableValueInt(int),
                .Color => |color| uiNewTableValueColor(color.r, color.g, color.b, color.a),
            } orelse error.InitTableValue;
        }
        pub const String = uiTableValueString;
        pub const Image = uiTableValueImage;
        pub const Int = uiTableValueInt;
        pub const Color = uiTableValueColor;
    };
    pub const Model = opaque {
        pub const ColumnNeverEditable: c_int = -1;
        pub const ColumnAlwaysEditable: c_int = -2;
        pub const Handler = extern struct {
            NumColumns: *const fn (*Handler, *Model) callconv(.C) c_int,
            ColumnType: *const fn (*Handler, *Model, c_int) callconv(.C) Value.Type,
            NumRows: *const fn (*Handler, *Model) callconv(.C) c_int,
            CellValue: *const fn (*Handler, *Model, c_int, c_int) callconv(.C) ?*Value,
            SetCellValue: *const fn (*Handler, *Model, c_int, c_int, ?*const Value) callconv(.C) void,
        };

        pub fn uiNewTableModel(_: *Table.Model.Handler) ?*Table.Model{}
        pub fn uiFreeTableModel(_: *Table.Model) void{}
        pub fn uiTableModelRowInserted(_: ?*Table.Model, _: c_int) void{}
        pub fn uiTableModelRowChanged(_: ?*Table.Model, _: c_int) void{}
        pub fn uiTableModelRowDeleted(_: ?*Table.Model, _: c_int) void{}

        pub fn New(mh: *Handler) !*Model {
            return uiNewTableModel(mh) orelse error.InitModel;
        }
        pub const Free = uiFreeTableModel;
        pub const RowInserted = uiTableModelRowInserted;
        pub const RowChanged = uiTableModelRowChanged;
        pub const RowDeleted = uiTableModelRowDeleted;
    };
    pub const TextColumnOptionalParams = extern struct {
        ColorModelColum_: c_int,
    };
    pub const ColumnParameters = union(enum) {
        Text: struct { text_colum_: c_int, editable_colum_: c_int, text_params: ?*TextColumnOptionalParams },
        Image: struct { image_colum_: c_int },
        ImageText: struct { image_colum_: c_int, text_colum_: c_int, editable_colum_: c_int, text_params: ?*TextColumnOptionalParams },
        Checkbox: struct { checkbox_colum_: c_int, editable_colum_: c_int },
        CheckboxText: struct { checkbox_colum_: c_int, checkbox_editable_colum_: c_int, text_colum_: c_int, text_editable_colum_: c_int, text_params: ?*TextColumnOptionalParams },
        ProgressBar: struct { progress_colum_: c_int },
        Butto_: struct { button_colum_: c_int, button_clickable_colum_: c_int },
    };
    pub fn AppendColumn(t: *Table, name: [*:0]const u8, params: ColumnParameters) void {
        switch (params) {
            .Text => |p| uiTableAppendTextColumn(t, name, p.text_column, p.editable_column, p.text_params),
            .Image => |p| uiTableAppendImageColumn(t, name, p.image_column),
            .ImageText => |p| uiTableAppendImageTextColumn(t, name, p.image_column, p.text_column, p.editable_column, p.text_params),
            .Checkbox => |p| uiTableAppendCheckboxColumn(t, name, p.checkbox_column, p.editable_column),
            .CheckboxText => |p| uiTableAppendCheckboxTextColumn(t, name, p.checkbox_column, p.checkbox_editable_column, p.text_column, p.text_editable_column, p.text_params),
            .ProgressBar => |p| uiTableAppendProgressBarColumn(t, name, p.progress_column),
            .Button => |p| uiTableAppendButtonColumn(t, name, p.button_column, p.button_clickable_column),
        }
    }
    pub fn HeaderVisible(t: *Table) bool {
        return uiTableHeaderVisible(t) == 1;
    }
    pub fn HeaderSetVisible(t: *Table, visible: bool) void {
        uiTableHeaderSetVisible(t, @intFromBool(visible));
    }
    pub const Params = extern struct {
        Model: *Model,
        RowBackgroundColorModelColum_: c_int,
    };
    pub fn New(params: *Params) !*Table {
        return uiNewTable(params) orelse error.InitTable;
    }

    pub fn uiTableAppendTextColumn(_: *Table, _: [*:0]const u8, _: c_int, _: c_int, _: ?*Table.TextColumnOptionalParams) void{}
    pub fn uiTableAppendImageColumn(_: *Table, _: [*:0]const u8, _: c_int) void{}
    pub fn uiTableAppendImageTextColumn(_: *Table, _: [*:0]const u8, _: c_int, _: c_int, _: c_int, _: ?*Table.TextColumnOptionalParams) void{}
    pub fn uiTableAppendCheckboxColumn(_: *Table, _: [*:0]const u8, _: c_int, _: c_int) void{}
    pub fn uiTableAppendCheckboxTextColumn(_: *Table, _: [*:0]const u8, _: c_int, _: c_int, _: c_int, _: c_int, _: ?*Table.TextColumnOptionalParams) void{}
    pub fn uiTableAppendProgressBarColumn(_: *Table, _: [*:0]const u8, _: c_int) void{}
    pub fn uiTableAppendButtonColumn(_: *Table, _: [*:0]const u8, _: c_int, _: c_int) void{}
    pub fn uiTableHeaderVisible(_: *Table) c_int{}
    pub fn uiTableHeaderSetVisible(_: *Table, _: c_int) void{}
    pub fn uiNewTable(_: *Table.Params) ?*Table{}
    pub fn uiTableOnRowClicked(_: *Table, _: ?*const fn (?*Table, c_int, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiTableOnRowDoubleClicked(_: *Table, _: ?*const fn (?*Table, c_int, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiTableHeaderSetSortIndicator(_: *Table, _: c_int, _: Table.Value.SortIndicator) void{}
    pub fn uiTableHeaderSortIndicator(_: *Table, _: c_int) Table.Value.SortIndicator{}
    pub fn uiTableHeaderOnClicked(_: *Table, _: ?*const fn (?*Table, c_int, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}
    pub fn uiTableColumnWidth(_: *Table, _: c_int) c_int{}
    pub fn uiTableColumnSetWidth(_: *Table, _: c_int, _: c_int) void{}

    pub const OnRowClicked = uiTableOnRowClicked;
    pub const OnRowDoubleClicked = uiTableOnRowDoubleClicked;
    pub const HeaderSetSortIndicator = uiTableHeaderSetSortIndicator;
    pub const HeaderSortIndicator = uiTableHeaderSortIndicator;
    pub const HeaderOnClicked = uiTableHeaderOnClicked;
    pub const ColumnWidth = uiTableColumnWidth;
    pub const ColumnSetWidth = uiTableColumnSetWidth;

    pub const SelectionMode = enum(c_int) {
        None = 0,
        ZeroOrOne = 1,
        One = 2,
        ZeroOrMany = 3,
    };

    pub fn uiTableGetSelectionMode(_: *Table) Table.SelectionMode{}
    pub fn uiTableSetSelectionMode(_: *Table, _: Table.SelectionMode) void{}
    pub fn uiTableOnSelectionChanged(_: *Table, _: ?*const fn (?*Table, ?*anyopaque) callconv(.C) void, _: ?*anyopaque) void{}

    pub fn uiTableGetSelection(_: *Table) ?*Table.Selection{}
    pub fn uiTableSetSelection(_: *Table, _: *Table.Selection) void{}
    pub fn uiFreeTableSelection(_: *Table.Selection) void{}

    pub const GetSelectionMode = uiTableGetSelectionMode;
    pub const SetSelectionMode = uiTableSetSelectionMode;
    pub const OnSelectionChanged = uiTableOnSelectionChanged;

    pub const Selection = extern struct {
        NumRows: c_int,
        Rows: *c_int,
    };

    pub const GetSelection = uiTableGetSelection;
    pub const SetSelection = uiTableSetSelection;
};

pub const Pi = @as(f64, 3.14159265358979323846264338327950288419716939937510582097494459);
const std = @import("std");
