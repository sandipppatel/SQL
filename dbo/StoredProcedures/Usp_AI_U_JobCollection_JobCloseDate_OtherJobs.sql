
CREATE   PROCEDURE [dbo].[Usp_AI_U_JobCollection_JobCloseDate_OtherJobs]       
-- =============================================       
-- Author      : Sunil Jadhav       
-- Create date : 02-10-2025       
-- Description : Update Job Status as Close       
-- =============================================       
/*  
Change History  
Srno   Updated date      User            DESC  
*/  
AS       
BEGIN          
    BEGIN TRY       
        SET NOCOUNT ON;   
		
             UPDATE JOBCollection
             SET JobStatus    = 0,
                 JobCloseDate = GETDATE()
             WHERE ExpirationDate < GETDATE()
               AND JobStatus = 1
               AND OtherJobsUniqueID IS NOT NULL


        SET NOCOUNT OFF;      
    END TRY       
    BEGIN CATCH       
        EXEC dbo.Usperrorhandling;  
    END CATCH;       
END;

GO

