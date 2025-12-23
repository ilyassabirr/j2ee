package com.pfa.meetingservice.service;

import com.pfa.meetingservice.model.Meeting;
import com.pfa.meetingservice.repository.MeetingRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class MeetingService {

    private final MeetingRepository repository;

    public Meeting createMeeting(String hostUsername) {
        // Generate a simple room name
        String roomName = "room-" + UUID.randomUUID().toString().substring(0, 8);

        Meeting meeting = Meeting.builder()
                .roomName(roomName)
                .hostUsername(hostUsername)
                .createdAt(LocalDateTime.now())
                .isActive(true)
                .build();
        return repository.save(meeting);
    }

    public Meeting getMeeting(String roomName) {
        return repository.findByRoomName(roomName)
                .orElse(null);
    }
}
