magnitude_init:
	fish -c 'magnitude_init'

magnitude_list:
	cd "$(ROOT_DIR)" && sh models/magnitude/fetch-model.sh 3 >> models/magnitude/model.list

magnitude_models:
	magnitude models list

magnitude_download:
	cd "$(ROOT_DIR)" && xargs -r -I '{}' magnitude models pull '{}' < models/magnitude/model.list

.PHONY: magnitude_init magnitude_list magnitude_models magnitude_download
