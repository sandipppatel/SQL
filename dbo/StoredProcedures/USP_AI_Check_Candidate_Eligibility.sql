 
CREATE PROCEDURE [USP_AI_Check_Candidate_Eligibility] 
-- ============================================= 
-- Author       : Kushal K P 
-- Create Date  : 19-02-2025 
-- Description  : Checks if a candidate exists, is not AI parsed, or needs re-parsing if the profile was last updated 3+ months ago.
-- Usage        : EXEC dbo.[USP_AI_Check_Candidate_Eligibility] @CandidateID = 12345 
-- =============================================  
--Change History 
--Sr,No   Name              Date             CAB ID/Reason                           Changes  
-- 1      Kushal K P        26/02/2025       Not required check last updated         Removed, Checks re-parsing if the profile was last updated 3+ months ago
-- ============================================= 
@CandidateID INT 
AS 
BEGIN 
    BEGIN TRY 
        -- Prevent extra result sets from being returned 
        SET NOCOUNT ON; 
 
        -- Check if the candidate meets the criteria 
        IF EXISTS (  
            SELECT 1  
            FROM dbo.CandidateMaster CM WITH (NOLOCK)  
            WHERE CM.CandidateID = @CandidateID 
                AND NOT EXISTS (  
                    SELECT 1 FROM AIDataLake.dbo.CandidateInformationMetaData CI WITH (NOLOCK)  
                    WHERE CM.CandidateID = CI.CandidateID 
                ) 
                 
        ) 
        BEGIN 
            SELECT 1 AS Eligible; 
        END 
        ELSE 
        BEGIN 
            SELECT 0 AS Eligible; 
        END 
 
        SET NOCOUNT OFF; 
    END TRY 
    BEGIN CATCH 
        EXEC dbo.uspErrorHandling; 
    END CATCH; 
 
END

GO

