
CREATE PROCEDURE [usp_SC_IU_Submission_RTR]
	
--============================
--Author		: Haresh Kyada
--Created On	: 29 JUL 2022
--Description	: update submission record based on CRA mail send to candidate and candidate is agree for RTR
--========================================
@SubmissionID INT=0,
@Birthdate DATETIME=NULL,
@IsRTS BIT=0,
@ConfirmedDOB VARCHAR(10)=NULL,
@Comment VARCHAR(500)=NULL,
@CompanyID INT=0
AS
    BEGIN
        BEGIN TRY
            SET NOCOUNT ON;
            			 
			UPDATE [dbo].[SubmissionMaster]
				SET IsRTS = @IsRTS
            WHERE SubmissionID = @SubmissionID
             
			DECLARE @CandidateID INT=0
			SELECT @CandidateID=CandidateID  FROM Selection S WITH(NOLOCK)
				INNER JOIN MultipleSelection MS WITH(NOLOCK)
					ON MS.SelectionID=S.SelectionID
				INNER JOIN SubmissionTxn sTxn WITH(NOLOCK)
					ON sTxn.MultipleSelectionID=MS.MultipleSelectionID
			WHERE sTxn.SubmissionID=@SubmissionID

			--
			IF NOT EXISTS(SELECT 1 FROM SubmissionCRATxn WITH(NOLOCK) WHERE SubmissionID=@SubmissionID)
				BEGIN
					INSERT INTO SubmissionCRATxn
					(
						SubmissionID
						,IsAccepted
						,Comment
						,CreatedDate
					)
					VALUES
					(
						@SubmissionID
						,@IsRTS
						,@Comment
						,GETDATE()
					)
				END
			ELSE
				BEGIN
					UPDATE SubmissionCRATxn
					SET IsAccepted=@IsRTS
						,Comment=@Comment
						,CreatedDate=GETDATE()
					WHERE SubmissionID=@SubmissionID
				END
             --Update Candidate Birthdate
            IF @Birthdate IS NOT NULL
				BEGIN
                    IF NOT EXISTS (SELECT 1 FROM vw_SC_HiredCandidateList Vw WITH (NOLOCK) WHERE VW.CandidateID = @CandidateID)
						BEGIN
							UPDATE CandidateMaster
								SET Birthdate = @Birthdate
							WHERE CandidateID = @CandidateID
						END
				END
					
            SET NOCOUNT OFF;
        END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;             
        END CATCH;
    END;

GO

