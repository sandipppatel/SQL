CREATE PROCEDURE [dbo].[Beta_Usp_Get_JobCollection_DirectEmployer]    

/*      
 Author   : Brijesh       
 Created date : 15 May 2025     
 Description  : List Of open requirement to display in TalentArbor job seeker search requirement 
 */  

    @JobCollectionIDs dbo.JobCollectionIDList READONLY    
AS    
BEGIN    
    BEGIN TRY    
        SET NOCOUNT ON;    

        SELECT     
            JC.JobCollectionID as EmployerJobID,     
            JC.Client,     
            JC.JobTitle ,
			JC.Location
        FROM     
            JobCollection JC WITH (NOLOCK)    
			INNER JOIN @JobCollectionIDs AS IDs
            ON JC.JobCollectionID = IDs.JobCollectionID
        WHERE     
            JC.JVID IS NOT NULL     
            AND JC.JVID != ''    
            AND JC.Location IS NOT NULL     
            AND JC.Location != ''    
            AND JC.Source = 'Direct Employer'     
            AND JC.IsActive = 1    
    END TRY    
    BEGIN CATCH    
        EXEC dbo.uspErrorHandling;    
    END CATCH    
END

GO

