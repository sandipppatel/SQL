CREATE PROCEDURE [dbo].[Beta_Usp_Get_JobCollection_DirectEmployer_ByCandidate]  
-- =============================================  
-- Author      : Brijesh  
-- Create date : 14-05-2025  
-- Description : Get JobCollection for Direct Employer where JVID and Location are present  
-- =============================================  
@JobCollectionID INT = 0  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        SELECT   
            JC.JobCollectionID as EmployerJobID,   
            JC.Client,   
            JC.JobTitle,
			JC.Location 
        FROM   
            JobCollection JC WITH (NOLOCK)  
        WHERE   
            JC.JVID IS NOT NULL   
            AND JC.JVID != ''  
            AND JC.Location IS NOT NULL   
            AND JC.Location != ''  
            AND JC.Source = 'Direct Employer'   
            AND JC.IsActive = 1  
   AND JC.JobCollectionID = @JobCollectionID  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;  
    END CATCH  
END

GO

