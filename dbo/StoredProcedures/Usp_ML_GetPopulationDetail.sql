CREATE PROCEDURE [Usp_ML_GetPopulationDetail]

/*
Author		: Sandip Patel
Created On	: 08/Mar/2021
Description	: Get City Population detail
Parameters	: 
		 
*/ 
@Zipcode  Varchar(15)      = ''
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            
			
			select PopulationGreaterThan	,Score
			 from [dbo].[LAIPopulationScore] WITH(NOLOCK) where isactive  = 1  order by PopulationGreaterThan desc


             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC uspErrorHandling;
         END CATCH;
     END;

GO

