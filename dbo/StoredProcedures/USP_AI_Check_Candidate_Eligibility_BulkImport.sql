CREATE PROCEDURE [dbo].[USP_AI_Check_Candidate_Eligibility_BulkImport]   
-- =============================================   
-- Author       : Kushal K P   
-- Create Date  : 14-05-2025   
-- Description  : Checks if a candidate is eligible based on the following criteria: 
--               1. If the candidate does not exist in the AIDataLake(CandidateInformationMetaData) (eligible by default). 
--               2. If the candidate exists in the AIDataLake(CandidateJsonMetaData) but the profile was updated more than 24 hours ago (eligible). 
--               3. If the candidate exists in the AIDataLake(CandidateJsonMetaData) and the profile was updated within the last 24 hours (not eligible). 
-- Usage        : EXEC dbo.[USP_AI_Check_Candidate_Eligibility_BulkImport] @CandidateID = 2832030   
-- =============================================   
-- Change History   
-- Sr,No   Name              Date             CAB ID/Reason                           Changes    
--   
--   
-- =============================================   
@CandidateID INT  
AS 
BEGIN   
    BEGIN TRY   
        SET NOCOUNT ON;   
         
        -- Check if candidate doesn't exist in metadata (eligible by default) 
        IF NOT EXISTS (    
            SELECT 1    
            FROM AIDataLake.dbo.CandidateInformationMetaData WITH (NOLOCK)    
            WHERE CandidateID = @CandidateID 
        ) 
        BEGIN 
            SELECT 1 AS Eligible;   
        END 
        ELSE   
        BEGIN   
            DECLARE  
                @LatestMetaDataID INT, 
                @LatestJsonDate DATETIME; 
                 
            -- Get latest metadata ID for candidate 
            SELECT TOP 1 @LatestMetaDataID = CandidateInformationMetaDataID   
            FROM AIDataLake.dbo.CandidateInformationMetaData WITH (NOLOCK)   
            WHERE CandidateID = @CandidateID   
            ORDER BY CreatedDate DESC; 
             
            -- Get latest JSON profile update time (sorted to get the most recent) 
            SELECT @LatestJsonDate = MAX(CreatedDate)   
            FROM AIDataLake.dbo.CandidateJsonMetaData WITH (NOLOCK)   
            WHERE CandidateInformationMetaDataID = @LatestMetaDataID; 
             
            -- Check eligibility 
            IF @LatestJsonDate IS NULL -- No profile exists yet 
                OR @LatestJsonDate < DATEADD(HOUR, -24, GETDATE())   
            BEGIN   
                SELECT 1 AS Eligible; -- Eligible (no profile or older than 24h) 
            END   
            ELSE   
            BEGIN   
                SELECT 0 AS Eligible; -- Not eligible (recent update) 
            END   
        END   
         
        SET NOCOUNT OFF;   
    END TRY   
    BEGIN CATCH   
        EXEC dbo.uspErrorHandling;   
    END CATCH;   
END

GO

