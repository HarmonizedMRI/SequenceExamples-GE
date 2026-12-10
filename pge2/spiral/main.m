% actions
createSequenceFile = 1;
reconstruct = 0;

if createSequenceFile
    %---------------------------------------------------------------
    % write spiral.seq
    %---------------------------------------------------------------
    %system('git clone --branch v1.9.1 git@github.com:toppeMRI/toppe.git');
    %addpath toppe
    writeIntSpiralFW;   % Writes spiral.seq, and sets 'sys'.

    %---------------------------------------------------------------
    % Convert to spiral.pge
    %---------------------------------------------------------------

    % convert to pge2 sequence object
    pge = pulseg.fromSeq('spiral.seq');  

    % system limits
    psd_rf_wait  = 100e-6;   % RF–gradient delay (s), scanner-specific
    psd_grd_wait = 100e-6;   % ADC–gradient delay (s), scanner-specific
    b1_max   = 0.25;         % Gauss
    g_max    = 5;            % Gauss/cm
    slew_max = 20;           % Gauss/cm/ms
    coil     = 'xrm';        % See pge2.opts(). 'xrm' (MR750), 'hrmw' (Premier), 'magnus', ...

    sys_ge = pge2.opts(psd_rf_wait, psd_grd_wait, b1_max, g_max, slew_max, coil);

    % do PNS and basic checks
    PNSwt = [0.8 1 0.7];   % directional PNS weights, see pge2.pns()
    params = pge2.check(pge, sys_ge, 'PNSwt', PNSwt);

    % Write sequence to file
    pge2.serialize(pge, 'spiral.pge', 'pislquant', 1, 'params', params);

    % Plot
    figure; S = pge2.plot(pge, sys_ge, 'blockRange', [1 10], 'PNSwt', PNSwt, 'rotate', true);

    % Validate against the .seq file
    seq = mr.Sequence(sys);
    seq.read('spiral.seq');
    figure;
    pge2.validate(pge, sys_ge, seq, [], 'row', [], 'plot', true);
end

if reconstruct
    addpath ~/Programs/orchestra-sdk-2.1-1.matlab/
    PinvRecon_IntSpiral;

    % or:
    % recon_nufft;
end

