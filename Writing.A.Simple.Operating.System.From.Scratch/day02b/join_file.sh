
file_list=(
Loader.inf
Main.c
MikanLoaderPkg.dec
MikanLoaderPkg.dsc
)

for file in ${file_list[@]}
do
  echo "-- $file --"
  cat $file
done
