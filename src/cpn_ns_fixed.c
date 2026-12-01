#include "../include/macro.h"
#include "../include/cpn_nestsampl.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

static double cooled_charge(CPN_Conf const *conf, CPN_Conf *aux,
							Geometry const *geo, CPN_Param const *param)
{
	copyconf(conf, param, aux);
	for (int step=0; step<param->d_coolsteps; step++)
		cooling(aux, geo, param);
	return topo_charge(aux, geo, param, 0);
}

static double wall_clock(void)
{
	struct timespec time;
	if (clock_gettime(CLOCK_MONOTONIC, &time) != 0)
	{
		perror("clock_gettime");
		exit(EXIT_FAILURE);
	}
	return (double)time.tv_sec + (double)time.tv_nsec * 1.0e-9;
}

int main(int argc, char **argv)
{
	if (argc != 3 && argc != 4)
	{
		printf("Compiled with N = %d\n", N);
		printf("Usage: %s INPUT START_CONFIGURATION [ENERGY_DENSITY_CUTOFF]\n", argv[0]);
		return EXIT_FAILURE;
	}

	CPN_Param param = {0};
	read_input(argv[1], &param);
	if (param.d_theta != 0.0 || param.d_N_replica_pt != 1 || param.d_L_defect != 0 ||
		param.d_size[0] < 2 || param.d_size[1] < 2 || param.d_num_micro < 0 ||
		param.d_coolsteps < 0 || param.d_stoc_single_site_upd < 1 ||
		param.d_rng_start != 0 || param.d_N_meas_ns < 1)
	{
		fprintf(stderr, "Expected a single periodic theta=0 lattice and a fresh RNG seed.\n");
		return EXIT_FAILURE;
	}

	NS_Param constraint = {0};
	if (argc == 4)
	{
		char *end;
		constraint.conf_energy = strtod(argv[3], &end);
		if (end == argv[3] || *end || !isfinite(constraint.conf_energy))
		{
			fprintf(stderr, "Invalid energy-density cutoff: %s\n", argv[3]);
			return EXIT_FAILURE;
		}
	}

	Geometry geo;
	CPN_Conf conf = {0}, aux = {0};
	init_geometry(&geo, &param);
	allocate_CPN_conf(&conf, &param);
	init_bound_cond(&conf, 0, &param);
	allocate_CPN_conf(&aux, &param);
	read_CPN_conf_from_file(&conf, &param, argv[2]);
	double const initial_energy = energy_density(&conf, &geo, &param);
	if (!isfinite(initial_energy) || (argc == 4 && initial_energy >= constraint.conf_energy))
	{
		fprintf(stderr, "Starting energy %.17g must be finite and below the cutoff %.17g.\n",
				initial_energy, constraint.conf_energy);
		return EXIT_FAILURE;
	}
	double const initial_charge = cooled_charge(&conf, &aux, &geo, &param);
	if (!isfinite(initial_charge))
	{
		fprintf(stderr, "Nonfinite cooled charge in starting configuration.\n");
		return EXIT_FAILURE;
	}
	if (argc == 3)
	{
		printf("%.17g %.17g\n", initial_energy, initial_charge);
	}
	else
	{
		RNG_Param rng;
		init_rng_state(&rng, &param);
		puts("block,epsilon,q_u,z_acceptance,u_acceptance,kernel_seconds");
		printf("0,%.17g,%.17g,0,0,0\n", initial_energy, initial_charge);
		for (int block=1; block<param.d_N_meas_ns; block++)
		{
			double z_acceptance, u_acceptance;
			double const begin = wall_clock();
			double const energy = constrained_heatbath_block(&conf, &param, &constraint, &geo,
															&rng, &z_acceptance, &u_acceptance);
			double const elapsed = wall_clock() - begin;
			printf("%d,%.17g,%.17g,%.9g,%.9g,%.9g\n", block, energy,
				   cooled_charge(&conf, &aux, &geo, &param), z_acceptance, u_acceptance, elapsed);
		}
	}

	free_CPN_conf(&aux, &param);
	free_bound_cond(&conf, &param);
	free_CPN_conf(&conf, &param);
	free_geometry(&geo, &param);
	free_param(&param);
	return ferror(stdout) ? EXIT_FAILURE : EXIT_SUCCESS;
}
