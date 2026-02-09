CREATE PROCEDURE [Usp_ML_GetJobCollectionZipcode] 

/*
author		: sandip patel.
updated on	: 10/jan/2020
description	: get zipcode from jobcolection 
parameters	: 
*/

as
     begin
         begin try
             set nocount on;
             select distinct
                    zipcode
             from jobcollection with (nolock) where zipcode is not null and zipcode <> '';
             set nocount off;
         end try
         begin catch
             exec usperrorhandling;
         end catch;
     end;

GO

