
CREATE PROCEDURE [dbo].[USP_I_CandidateEmailValidationTxn]
-- =============================================
-- Author:       Vinay Krishna & Gemini
-- Created On:   2025-09-24
-- Description:  Insert a batch of candidates for ProcessZeroBounce validation
-- Version:      2.0 (Includes all business rules)
-- =============================================      
/*  
Change History  
Srno   Updated date   User            DESC  

*/ 
AS
BEGIN
  BEGIN TRY 
    SET NOCOUNT ON;
	DECLARE @CreatedBy NVARCHAR(100) = SYSTEM_USER;  -- ✅ declare & assign
    DECLARE @ProcessedTime DATETIME = SYSDATETIME(); -- example extra variable

    /*
       Insert into CandidateEmailValidationTxn:
       - Match EmailAddress in staging with CandidateMaster.Email
       - Map ZeroBounceStatusText to ZeroBounceStatusID
       - Skip candidates already validated
    */

    INSERT INTO dbo.CandidateEmailValidationTxn
    (
        CandidateID,
        ZeroBounceStatusID,
        ZeroBounceSubStatus,
        ZeroBounceQualityScore,
        CreatedDate,
        CreatedBy
    )
    SELECT
        CM.CandidateID,
        ZBSM.ZeroBounceStatusID,
        S.ZB_SubStatus,
        S.ZeroBounceQualityScore,
        GETDATE(),
        @CreatedBy
    FROM dbo.ZeroBounceCandidate AS S WITH (NOLOCK)
    INNER JOIN dbo.CandidateMaster AS CM WITH (NOLOCK) ON S.EmailAddress = CM.Email
    INNER JOIN dbo.ZeroBounceStatusMaster AS ZBSM WITH (NOLOCK) ON S.ZeroBounceStatusText = ZBSM.ZeroBounceStatusText
    LEFT JOIN dbo.CandidateEmailValidationTxn AS TX WITH (NOLOCK) ON TX.CandidateID = CM.CandidateID
    WHERE TX.CandidateID IS NULL;  -- avoid duplicates


SET NOCOUNT OFF;      
    END TRY       
    BEGIN CATCH       
        EXEC dbo.Usperrorhandling;  
    END CATCH; 
    END;

GO

