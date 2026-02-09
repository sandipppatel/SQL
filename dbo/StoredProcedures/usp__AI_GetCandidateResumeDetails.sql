CREATE PROCEDURE [usp__AI_GetCandidateResumeDetails]  
    @CandidateID INT,  
    @SourceID INT  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    -- Declare variables for the database name  
    DECLARE @DatabaseName NVARCHAR(50);  
    DECLARE @SQL NVARCHAR(MAX);  
  
    -- Determine the database based on SourceID  
    IF @SourceID = 1  
    BEGIN  
        SET @DatabaseName = 'TalentArbor';  
    END  
    ELSE IF @SourceID = 2  
    BEGIN  
        SET @DatabaseName = 'TalentArbor';  
    END  
    ELSE  
    BEGIN  
        -- Invalid SourceID error handling  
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
            cm.CandidateID = @CandidateID';  
  
    -- Execute the dynamic SQL  
    EXEC sp_executesql @SQL, N'@CandidateID INT', @CandidateID;  
END;

GO

