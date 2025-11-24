# 📱 Mobile Device Control - Design Guide

## Tổng quan

Phiên bản mobile của trang Manual Device Control được thiết kế tối ưu cho điện thoại (iOS & Android) với focus vào:
- **Touch-friendly**: Kích thước nút ≥44px
- **1 cột layout**: Full-width trên mobile (<640px)
- **Realtime feedback**: Loading states, toast notifications
- **Quick Actions**: Sticky bottom bar với các hành động nhanh

## Layout & Responsive

### Breakpoints
- **Mobile**: <640px - 1 cột full-width
- **Tablet**: 640px-1024px - 2 cột
- **Desktop**: >1024px - 3 cột (giữ nguyên)

### Spacing
- **Card padding**: 20px
- **Gap giữa cards**: 16px
- **Touch target**: ≥44px (WCAG AA compliant)

## Components

### 1. MobileDeviceCard

**Features:**
- Icon lớn (40px) với background màu
- Status badge (Đang bật/Đang tắt)
- Toggle switch lớn (scale 1.1x)
- Collapse/Expand cho actions phụ
- Loading indicator khi đang xử lý
- Last updated timestamp

**Props:**
```dart
MobileDeviceCard(
  name: 'Đèn',
  isOn: true,
  icon: Icons.lightbulb,
  iconColor: AppColors.sensorLight,
  onToggle: () => {},
  actions: [DeviceAction(...)], // Optional
  lastUpdated: '2s trước',
  isLoading: false,
)
```

### 2. QuickActionsBar

**Features:**
- Sticky bottom bar (always visible)
- Tối đa 3 actions
- Disabled khi offline
- Confirmation dialog cho actions rủi ro

**Usage:**
```dart
QuickActionsBar(
  isConnected: true,
  actions: [
    QuickAction(
      label: 'Tắt tất cả Relay',
      icon: Icons.power_off,
      color: AppColors.statusDanger,
      onPressed: (context) => {},
      requiresConfirmation: true,
    ),
  ],
)
```

## Realtime Features

### MQTT Integration
- Auto-connect khi toggle device
- Connection status indicator ở header
- Retry logic với exponential backoff
- Offline mode: Disable actions, show warning

### Feedback
- **Loading**: Spinner trong card (0.5-2s)
- **Success**: Toast notification (1s)
- **Error**: Toast với error message (2s)
- **Last Updated**: Real-time timestamp

## Device Priority Order

Thiết bị hiển thị theo thứ tự ưu tiên (thường dùng lên trước):
1. Đèn
2. Quạt
3. Cửa
4. Relay 1-4
5. Tự động

## Accessibility

### WCAG AA Compliance
- **Touch targets**: ≥44x44px
- **Contrast ratio**: ≥4.5:1 cho text
- **Color + Text**: Status không chỉ dựa vào màu
- **Screen reader**: aria-label cho tất cả buttons

### Keyboard Navigation
- Tab để điều hướng
- Enter/Space để toggle
- Escape để đóng dialogs

## Performance

### Optimizations
- **Lazy loading**: Render cards khi scroll vào view
- **Debouncing**: Prevent multiple rapid taps
- **Caching**: Show last-known state khi offline
- **Minimal reflow**: Load data as JSON

## Testing

### Test Checklist
- [ ] Tap targets ≥44px
- [ ] Sticky quick bar không che content
- [ ] Offline mode hoạt động đúng
- [ ] Loading states hiển thị đúng
- [ ] Toast notifications không overlap
- [ ] Collapse/Expand smooth
- [ ] Confirmation dialogs hoạt động
- [ ] iOS Safari compatibility
- [ ] Android Chrome compatibility

### Test Devices
- iPhone 14/13/SE (iOS Safari)
- Android (Chrome)
- Tablet (iPad, Android tablet)

## Integration Notes

### MQTT Topics
```dart
// Subscribe to device states
mqttService.subscribe('devices/+/state');

// Publish control command
mqttService.publish('devices/{deviceId}/control', {
  'action': 'on' | 'off',
  'timestamp': DateTime.now().toIso8601String(),
});
```

### Mock Data Mode
Để preview UI khi chưa có backend:
```dart
// Set mock mode
const bool USE_MOCK_DATA = true;

if (USE_MOCK_DATA) {
  // Use mock device states
  _deviceStates = {
    'light_1': true,
    'fan_1': false,
    // ...
  };
}
```

## Visual Design

### Colors
- **Background**: `#F8FAFC` (light) / `#1E1E2E` (dark)
- **Card**: `#FFFFFF` (light) / `#2A2A3C` (dark)
- **Primary**: `#10B981` (green/emerald)
- **Danger**: `#E74C3C` (red)
- **Muted**: `#94A3B8` (gray)

### Typography
- **Title**: 18px, FontWeight.w600
- **Status**: 12px, FontWeight.w500
- **Button**: 16px, FontWeight.w600

### Shadows
- **Card**: `BoxShadow(blurRadius: 8, offset: Offset(0, 2))`
- **Quick Bar**: `BoxShadow(blurRadius: 8, offset: Offset(0, -2))`

## File Structure

```
lib/
  common/
    widgets/
      mobile_device_card.dart    # Mobile-optimized device card
      quick_actions_bar.dart     # Sticky bottom actions bar
  features/
    devices/
      presentation/
        screens/
          devices_screen.dart     # Main mobile devices screen
```

## Next Steps

1. ✅ Mobile-optimized layout
2. ✅ Touch-friendly components
3. ✅ Quick actions bar
4. ✅ Realtime feedback
5. ⏳ Test trên thiết bị thật
6. ⏳ Video demo (20-30s)
7. ⏳ Performance optimization

## Demo Video Requirements

Video demo nên bao gồm:
- Scroll qua danh sách devices
- Toggle một vài devices
- Expand/collapse card với actions
- Quick actions (với confirmation)
- Offline mode behavior
- Toast notifications

---

**Version**: 1.0.0  
**Last Updated**: 2025-11-24  
**Author**: Flutter IoT App Team


