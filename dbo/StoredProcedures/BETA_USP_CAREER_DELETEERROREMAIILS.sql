CREATE PROCEDURE [BETA_USP_CAREER_DELETEERROREMAIILS]
/*
Author		:	Bhavesh Rabari
Created date	:	12 January 2021
Description	:	Delete errors from table every 10 minutes.
Execute/Parameters	:	EXEC	 [dbo].[BETA_USP_CAREER_DELETEERROREMAIILS] 
*/
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
			 
			DELETE FROM ERRORS WHERE ErrorDateTime < DATEADD(MINUTE,-10,GETDATE()) 

            SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH
            EXEC dbo.uspErrorHandling;
        END CATCH;
	END;

GO

