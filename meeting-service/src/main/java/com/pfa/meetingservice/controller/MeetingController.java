package com.pfa.meetingservice.controller;

import com.pfa.meetingservice.model.Meeting;
import com.pfa.meetingservice.service.MeetingService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/meetings")
@RequiredArgsConstructor
public class MeetingController {

    private final MeetingService service;

    @PostMapping("/create")
    public ResponseEntity<Meeting> createMeeting(@RequestParam String hostUsername) {
        return ResponseEntity.ok(service.createMeeting(hostUsername));
    }

    @GetMapping("/{roomName}")
    public ResponseEntity<Meeting> getMeeting(@PathVariable String roomName) {
        Meeting meeting = service.getMeeting(roomName);
        if (meeting != null) {
            return ResponseEntity.ok(meeting);
        }
        return ResponseEntity.notFound().build();
    }
}
