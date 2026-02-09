CREATE PROCEDURE [Usp_ML_GetPopulationByZipcode]

/*
Author		: Sandip Patel
Created On	: 08/Mar/2021
Description	: Get Population by zipcode
Parameters	: EXEC  [dbo].[Usp_ML_GetPopulationByZipcode] '10010'
		 
*/ 
@Zipcode  Varchar(15)      = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            
			 


select (
Select A.[Population] from [dbo].[MetropolitanAreaMaster] as A WITH(NOLOCK) inner join [dbo].[MetropolitanAreaZIPCode] as Z WITH(NOLOCK) ON  A.MetropolitanAreaID = Z.MetropolitanAreaID
where Exists ( Select 1 from [dbo].ZipcodeMaster ZP WITH(NOLOCK) where zp.zipcode = @zipcode and zp.ZIPCodeID = z.ZIPCodeID)) as Population, 
		L.ManualScoring , L.OverrideScore
		 from LAIManualScoring AS L WITH(NOLOCK) INNER JOIN [dbo].ZipcodeMaster ZP WITH(NOLOCK) on  ZP.CityID = L.CityID
Where zp.zipcode = @zipcode


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

