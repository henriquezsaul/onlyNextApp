import XCTest
import EventKit
import CoreLocation
@testable import OnlyNext

class MockCalendarService: CalendarService {
    var mockNextEvent: CalendarEvent?
    var mockAuthorizationStatus: EKAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        self.nextEvent = mockNextEvent
        self.authorizationStatus = mockAuthorizationStatus
    }

    func setMockEvent(_ event: CalendarEvent?) {
        self.mockNextEvent = event
        self.nextEvent = event
    }

    override func requestAccess() async -> Bool {
        self.authorizationStatus = .fullAccess
        return true
    }

    override func fetchNextEvent() async {
        self.nextEvent = mockNextEvent
    }
}

class MockLocationService: LocationService {
    var mockHasArrived: Bool = false
    var mockAuthorizationStatus: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        self.hasArrivedAtLocation = mockHasArrived
        self.authorizationStatus = mockAuthorizationStatus
    }

    func setMockArrival(_ arrived: Bool) {
        self.mockHasArrived = arrived
        self.hasArrivedAtLocation = arrived
    }

    override func requestPermission() {
        self.authorizationStatus = .authorizedWhenInUse
    }

    override func setupGeofence(for location: String) async {
        // Mock implementation
    }

    override func clearGeofence() {
        // Mock implementation
    }
}

class EventViewModelTests: XCTestCase {

    var calendarService: MockCalendarService!
    var locationService: MockLocationService!
    var permissionManager: PermissionManager!
    var viewModel: EventViewModel!

    override func setUp() {
        super.setUp()
        calendarService = MockCalendarService()
        locationService = MockLocationService()
        permissionManager = PermissionManager()
        viewModel = EventViewModel(
            calendarService: calendarService,
            locationService: locationService,
            permissionManager: permissionManager
        )
    }

    override func tearDown() {
        viewModel = nil
        calendarService = nil
        locationService = nil
        permissionManager = nil
        super.tearDown()
    }

    func testInitialState() {
        XCTAssertNil(viewModel.nextEvent)
        XCTAssertFalse(viewModel.hasArrived)
        XCTAssertFalse(viewModel.permissionsGranted)
    }

    func testEventUpdate() {
        let event = CalendarEvent(
            title: "Test Event",
            startDate: Date().addingTimeInterval(3600),
            endDate: Date().addingTimeInterval(5400)
        )

        calendarService.setMockEvent(event)

        let expectation = XCTestExpectation(description: "Event updated")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertEqual(self.viewModel.nextEvent?.id, event.id)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testArrivalUpdate() {
        locationService.setMockArrival(true)

        let expectation = XCTestExpectation(description: "Arrival updated")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertTrue(self.viewModel.hasArrived)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testPermissionsGranted() async {
        calendarService.mockAuthorizationStatus = .fullAccess
        locationService.mockAuthorizationStatus = .authorizedWhenInUse

        permissionManager.updateCalendarStatus(.fullAccess)
        permissionManager.updateLocationStatus(.authorizedWhenInUse)

        let expectation = XCTestExpectation(description: "Permissions granted")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            XCTAssertTrue(self.viewModel.permissionsGranted)
            expectation.fulfill()
        }

        wait(for: [expectation], timeout: 1.0)
    }

    func testEventHasEnded() {
        let pastEvent = CalendarEvent(
            title: "Past Event",
            startDate: Date().addingTimeInterval(-7200),
            endDate: Date().addingTimeInterval(-3600)
        )

        XCTAssertTrue(pastEvent.hasEnded)
        XCTAssertFalse(pastEvent.isHappening)
    }

    func testEventIsHappening() {
        let currentEvent = CalendarEvent(
            title: "Current Event",
            startDate: Date().addingTimeInterval(-1800),
            endDate: Date().addingTimeInterval(1800)
        )

        XCTAssertFalse(currentEvent.hasEnded)
        XCTAssertTrue(currentEvent.isHappening)
    }

    func testEventIsUpcoming() {
        let futureEvent = CalendarEvent(
            title: "Future Event",
            startDate: Date().addingTimeInterval(3600),
            endDate: Date().addingTimeInterval(5400)
        )

        XCTAssertFalse(futureEvent.hasEnded)
        XCTAssertFalse(futureEvent.isHappening)
        XCTAssertTrue(futureEvent.timeUntilStart > 0)
    }
}
