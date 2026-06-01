function bf = bloom_create(n, k)

    arguments
        n (1,1) double {mustBeInteger, mustBePositive}
        k (1,1) double {mustBeInteger, mustBePositive}
    end

    bf.bits  = false(1, n);
    bf.n     = n;
    bf.k     = k;
    bf.count = 0;

    rng(50, 'twister');
    bf.salt1 = randi(2^31 - 1);
    bf.salt2 = randi(2^31 - 1);
end
