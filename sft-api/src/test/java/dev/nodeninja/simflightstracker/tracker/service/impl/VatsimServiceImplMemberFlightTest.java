package dev.nodeninja.simflightstracker.tracker.service.impl;

import dev.nodeninja.simflightstracker.api.v2.model.Flight;
import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimDataApiResponse;
import dev.nodeninja.simflightstracker.tracker.adapter.vatsim.model.VatsimFlight;
import dev.nodeninja.simflightstracker.tracker.component.VatsimLiveDataCache;
import dev.nodeninja.simflightstracker.tracker.mapper.TrackerMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class VatsimServiceImplMemberFlightTest {
    @Mock
    private TrackerMapper mapper;
    @Mock
    private VatsimLiveDataCache cache;
    @InjectMocks
    private VatsimServiceImpl service;

    @BeforeEach
    void mapCallsign() {
        when(mapper.vatsimFlightToGeneric(any())).thenAnswer(call -> {
            var flight = new Flight();
            flight.setCallsign(call.<VatsimFlight>getArgument(0).getCallsign());
            return flight;
        });
    }

    private void online(VatsimFlight... flights) {
        var data = new VatsimDataApiResponse();
        data.setPilots(List.of(flights));
        when(cache.getVatsimLiveData()).thenReturn(data);
    }

    private static VatsimFlight flight(Integer cid, String callsign) {
        return VatsimFlight.builder().cid(cid).callsign(callsign).build();
    }

    @Test
    void findsTheMembersFlight() {
        online(flight(1, "QFA1"), flight(1547018, "SAA255"));
        assertEquals("SAA255", service.memberFlight("1547018").getCallsign());
    }

    @Test
    void nullWhenTheMemberIsNotFlying() {
        online(flight(1, "QFA1"), flight(null, "NOCID"));
        assertNull(service.memberFlight("1547018"));
    }

    @Test
    void nullBeforeTheFirstRefresh() {
        when(cache.getVatsimLiveData()).thenReturn(null);
        assertNull(service.memberFlight("1547018"));
    }
}
