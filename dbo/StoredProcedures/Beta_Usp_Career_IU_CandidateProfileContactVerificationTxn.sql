CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateProfileContactVerificationTxn]
-- =============================================
--		Author : Srishti Gaur
-- Create date : 26-10-2023
-- Description : Beta_Usp_Career_IU_CandidateProfileContactVerificationTxn 
--==============================================
    @CandidateID INT,
    @IsEmailVerified BIT
AS
BEGIN
	BEGIN TRY
    SET NOCOUNT ON
    IF EXISTS (SELECT 1 FROM CandidateMaster WHERE CandidateID = @CandidateID)
    BEGIN
        
		UPDATE CandidateMaster
        SET VerifiedByEmail = @IsEmailVerified,
			ModifiedDate = GETDATE()
        WHERE CandidateID = @CandidateID;
    END
	SET NOCOUNT OFF
	END TRY

  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END;

GO

