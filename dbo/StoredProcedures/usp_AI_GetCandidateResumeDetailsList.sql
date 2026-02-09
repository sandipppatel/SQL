CREATE PROCEDURE [dbo].[usp_AI_GetCandidateResumeDetailsList]  
    @CandidateIDs NVARCHAR(MAX),  -- Comma-separated INT values
    @SourceID INT  =1

/*  
-- =============================================  
-- Author     : Himanshu
-- Create date: 21 May 2025
-- Description: Fetch Candidate resume list
-- EXEC [usp_AI_GetCandidateResumeDetailsList]
-- =============================================
------------------------------------------------
*/  

AS  
BEGIN  
    SET NOCOUNT ON;  
  
    DECLARE @DatabaseName NVARCHAR(50);  
    DECLARE @SQL NVARCHAR(MAX);  
  
    -- Determine the database based on SourceID  
    IF @SourceID = 1 OR @SourceID = 2
    BEGIN  
        SET @DatabaseName = 'TalentArbor';  
    END  
    ELSE  
    BEGIN  
        RAISERROR ('Invalid SourceID provided. Valid values are 1 for SourcePros and 2 for SourceAbled.', 16, 1);  
        RETURN;  
    END  

    -- Dynamic SQL to query the correct database
    SET @SQL = '  
        SELECT   
            cm.CandidateID,   
            cm.FirstName,   
            cm.LastName,   
            dcr.HTMLResumeContent  
        FROM   
            [' + @DatabaseName + '].[dbo].[CandidateMaster] AS cm  
        INNER JOIN   
            [' + @DatabaseName + '].[dbo].[DisplayCandidateResume] AS dcr  
        ON   
            dcr.CandidateID = cm.CandidateID  
        WHERE   
            cm.CandidateID IN (
                SELECT TRY_CAST(value AS INT) 
                FROM STRING_SPLIT(@CandidateIDs, '','') 
                WHERE TRY_CAST(value AS INT) IS NOT NULL
            )';  
  
    -- Execute the dynamic SQL with parameter
    EXEC sp_executesql @SQL, N'@CandidateIDs NVARCHAR(MAX)', @CandidateIDs;  
END;

GO

