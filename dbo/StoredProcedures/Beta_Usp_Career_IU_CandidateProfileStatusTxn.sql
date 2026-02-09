CREATE PROCEDURE [Beta_Usp_Career_IU_CandidateProfileStatusTxn]
    @Reason NVARCHAR(MAX),
    @CandidateID INT,
    @DeactivateReasonID INT
AS
BEGIN
	DECLARE @StatusId INT = 2; --Deactivate and StatusId =1 for Active
	IF EXISTS (SELECT 1 FROM CandidateProfileStatusTxn WHERE candidateId = @CandidateID)
    BEGIN
        UPDATE CandidateProfileStatusTxn SET DeactivateReasonID = @DeactivateReasonID ,Reason = @Reason WHERE candidateId = @CandidateId;
    END
    ELSE
	BEGIN
		INSERT INTO CandidateProfileStatusTxn (Reason,CandidateID,DeactivateReasonID,StatusId,CreateDate)
		VALUES (@Reason,@CandidateID,@DeactivateReasonID,@StatusId,GETDATE());
	END;
END;

GO

