// A single, synchronous ready/valid channel. This interface contains no storage.
interface rv_channel_if #(
    parameter type PAYLOAD_T = logic [31:0]
) ();
    logic valid, ready;
    PAYLOAD_T payload;

    modport source (output valid, payload, input ready);
    modport sink   (input valid, payload, output ready);
    modport monitor(input valid, ready, payload);
endinterface
