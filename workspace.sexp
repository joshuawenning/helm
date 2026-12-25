(author "Joshua Wenning")
(why "Initialize Ship workspace")

(mount Std)

(open Std.Workspace)

(add
  (fn workspace () (returns Unit) (effects Graph)
    (do
      (topic
        (~topic Topic.Any)
        (~mode (Std.Option.Some Std.Codebase.TopicMode.Partial))
        (~export (Std.Option.Some Export.Manual)))
      (topic
        (~topic (Topic.Exact TopicName.live))
        (~mode (Std.Option.Some Std.Codebase.TopicMode.Whole))
        (~export (Std.Option.Some Export.Auto)))
      (let helm_lib
        (library (PackageName "helm") (~source (LibrarySource.HandWritten (RelDir "libs/helm")))))
      (let _hello
        (app
          (PackageName "hello")
          (~source (PackageSource.HandWritten (RelDir "apps/hello")))
          (~mounts [helm_lib])))
      (let _notes
        (app
          (PackageName "notes")
          (~source (PackageSource.HandWritten (RelDir "apps/notes")))
          (~mounts [helm_lib])))
      (let _fortune
        (app
          (PackageName "fortune")
          (~source (PackageSource.HandWritten (RelDir "apps/fortune")))
          (~mounts [helm_lib])))
      (let _tea
        (app
          (PackageName "tea")
          (~source (PackageSource.HandWritten (RelDir "apps/tea")))
          (~mounts [helm_lib])))
      (let _lighthouse
        (app
          (PackageName "lighthouse")
          (~source (PackageSource.HandWritten (RelDir "apps/lighthouse")))
          (~mounts [helm_lib])))
      ())))
