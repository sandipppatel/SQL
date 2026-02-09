  
CREATE PROCEDURE [dbo].[USP_AI_Get_Unparsed_DERequirementDetails]  
-- =============================================  
-- Author        : Kushal K P  
-- Create date   : 06 Jan 2026  
-- Description   : Fetch unparsed DE JobCollection requirements for AI processing  
-- =============================================  
-- Sr.No    Name            Date               Change  
-- 1          
-- =============================================  
AS  
BEGIN  
    BEGIN TRY  
  
        -- SET NOCOUNT ON added to prevent extra result sets  
        SET NOCOUNT ON;  
  
        -------------------------------------------------------  
        -- Temp table to hold the next requirement  
        -------------------------------------------------------  
        IF OBJECT_ID('tempdb..#NextDERequirement') IS NOT NULL  
            DROP TABLE #NextDERequirement;  
  
        CREATE TABLE #NextDERequirement  
        (  
            RequirementID              INT           NOT NULL,  
            JobTitleText               NVARCHAR(500) NULL,  
            RequirementJobDescription  NVARCHAR(MAX) NULL,  
            ClientName                 NVARCHAR(500) NULL,  
            SourceID                   INT           NOT NULL  
        );  
  
        -------------------------------------------------------  
        -- Fetch unparsed JobCollection records (SourceID = 3)  
        -------------------------------------------------------  
WITH PreferredStateExists AS  
(  
    SELECT 1 AS HasPreferredState  
    FROM JobCollection WITH (NOLOCK)  
    WHERE DEUniqueID IS NOT NULL  
      AND JobStatus = 1  
      AND StateShortName IN ('OH','DC','GA','IA','MO','KS','FL','NV')  
)  
INSERT INTO #NextDERequirement  
        (  
            RequirementID,  
            JobTitleText,  
            RequirementJobDescription,  
            ClientName,  
            SourceID  
        )  
  
SELECT DISTINCT TOP (64)  
    JC.JobCollectionID        AS RequirementID,  
    JC.JobTitle               AS JobTitleText,  
    JC.JobDescription         AS RequirementJobDescription,  
    JC.Client                 AS ClientName,  
    3                         AS SourceID  
FROM JobCollection JC WITH (NOLOCK)  
CROSS JOIN PreferredStateExists P  
WHERE JC.DEUniqueID IS NOT NULL  
  AND JC.JobStatus = 1  
  AND NOT EXISTS  
  (  SELECT 1  
        FROM JobCollectionAIParsedTxn JT WITH (NOLOCK)  
        WHERE JT.JobCollectionID = JC.JobCollectionID  
          AND JT.SourceID = 3  
  )  
  AND  
  (  
        (P.HasPreferredState = 1   
            AND JC.StateShortName IN ('OH','DC','GA','IA','MO','KS','FL','NV'))  
     OR  
        (P.HasPreferredState IS NULL  
            AND JC.StateShortName NOT IN ('OH','DC','GA','IA','MO','KS','FL','NV'))  
  )  
  
        -------------------------------------------------------  
        -- Return requirement details for AI processing  
        -------------------------------------------------------  
        SELECT  
            RequirementID,  
            JobTitleText,  
            RequirementJobDescription,  
            ClientName,  
            SourceID  
        FROM #NextDERequirement;  
  
        -------------------------------------------------------  
        -- Insert processed records into tracking table  
        -------------------------------------------------------  
        INSERT INTO dbo.JobCollectionAIParsedTxn  
        (  
            JobCollectionID,  
            SourceID  
        )  
        SELECT  
            RequirementID,  
            SourceID  
        FROM #NextDERequirement;  
  
        DROP TABLE #NextDERequirement;  
  
        SET NOCOUNT OFF;  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;  
    END CATCH  
END

GO

