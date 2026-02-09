
CREATE PROCEDURE[Usp_SC_GetJobScrapingCompanyID]
-- ==========================================================================================
-- Author:		Vishakha Thorave
-- Create date:	16 March 2022
-- Description:	get JobScrapingCompany ID
-- EXEC command:EXEC Usp_SC_GetJobScrapingCompanyID 3 

-- ==========================================================================================
-- Add the parameters for the stored procedure here
@ClientID    INT   = 0
AS
    BEGIN
        SET NOCOUNT ON;		
            BEGIN TRY		 
		        select top 1 JobScrapingCompanyID FROM ClientMaptoScrapingCompany where ClientID = @ClientID                                                
             END TRY
             BEGIN CATCH
                EXEC uspErrorHandling;
             END CATCH;
        SET NOCOUNT OFF;
   END;

GO

