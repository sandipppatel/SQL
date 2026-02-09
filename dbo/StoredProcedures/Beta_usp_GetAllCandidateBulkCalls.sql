  
-- =============================================  
-- Author        : Final Patel  
-- Create date   : 2025-04-09  
-- Description   : Get candidate details in bulk for a specific requirement and action  
-- Parameters    : EXEC [dbo].[Beta_usp_Get_CandidateBulkCalls]   
--                   @CandidateIDs = '101,102,103',   
--                   @RequirementID = 1,   
--                   @ActionTaken = 2  
-- =============================================  
  
CREATE PROCEDURE [dbo].[Beta_usp_GetAllCandidateBulkCalls]  
    @CandidateIDs VARCHAR(MAX),  
    @RequirementID INT,  
    @ActionTaken INT  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON;  
  
        -- Temporary table to store parsed Candidate IDs  
        DECLARE @CandidateTable TABLE (CandidateID INT);  
  
        -- Insert parsed Candidate IDs into the temporary table  
        INSERT INTO @CandidateTable (CandidateID)  
        SELECT value FROM STRING_SPLIT(@CandidateIDs, ',');  
  
        -- Fetch Candidate details along with MultipleSelectionID  
        SELECT   
            cm.CandidateID,   
            cm.FirstName,   
            cm.LastName,   
            cm.CountryID,  
            -- Clean and prefix mobile number with country code if not already present  
            CASE   
                WHEN cm.Mobile LIKE CONCAT('+', cmtry.CountryCode, '%') THEN   
                    REPLACE(REPLACE(REPLACE(REPLACE(cm.Mobile, '-', ''), '(', ''), ')', ''), ' ', '')  
                ELSE   
                    CONCAT('+', cmtry.CountryCode,   
                        REPLACE(REPLACE(REPLACE(REPLACE(cm.Mobile, '-', ''), '(', ''), ')', ''), ' ', '')  
                    )  
            END AS Mobile,  
            s.SelectionID,  
            ms.MultipleSelectionID,  
            cmtry.CountryCode  
        FROM CandidateMaster cm WITH (NOLOCK)  
        INNER JOIN @CandidateTable c ON cm.CandidateID = c.CandidateID  
        LEFT JOIN Selection s WITH (NOLOCK)  
            ON cm.CandidateID = s.CandidateID   
            AND s.RequirementID = @RequirementID    
        LEFT JOIN MultipleSelection ms WITH (NOLOCK)  
            ON s.SelectionID = ms.SelectionID    
            AND ms.ActionTaken = @ActionTaken    
        LEFT JOIN CountryMaster cmtry WITH (NOLOCK)  
            ON cm.CountryID = cmtry.CountryID  
        ORDER BY cm.CandidateID DESC;  
    END TRY  
    BEGIN CATCH  
        EXEC dbo.uspErrorHandling;  
    END CATCH;  
END

GO

