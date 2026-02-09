

CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_CandidateAccomodationTxn]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 15 SEPT 2022
-- Description	: Insert or Update CandidateAccomodationTxn
-- =============================================
@CandidateAccomodationTxnId INT=0
,@CandidateID INT=0
,@IsAccomodationRequired BIT=0
,@CandidateNotes VARCHAR(500)=NULL
,@CreatedOrModifiedBy INT=1
,@IsActive BIT=0
,@AccomodationID INT=0
,@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;    
    BEGIN TRY		
		DECLARE @ID INT=0
		IF (@CandidateID>0)
			BEGIN
				IF(@CandidateAccomodationTxnId=0)
					BEGIN
						INSERT INTO CandidateAccomodationTxn(CandidateID
							,IsAccomodationRequired
							,CandidateNotes
							,CreatedDate
							,CreatedBy
							,IsActive
							,AccomodationID)
						VALUES(@CandidateID
							,@IsAccomodationRequired
							,@CandidateNotes
							,GETDATE()
							,@CreatedOrModifiedBy
							,@IsActive
							,@AccomodationID
						)
						SET @ID = IDENT_CURRENT('CandidateAccomodationTxn')
					END
				ELSE
					BEGIN
						UPDATE CandidateAccomodationTxn
						SET IsAccomodationRequired=@IsAccomodationRequired
							,CandidateNotes=@CandidateNotes
							,ModifiedDate=GETDATE()
							,ModifiedBy=@CreatedOrModifiedBy
							,IsActive=@IsActive
							,AccomodationID=@AccomodationID
						WHERE CandidateAccomodationTxnId=@CandidateAccomodationTxnId
							AND CandidateID=@CandidateID
					END					
			END
		SELECT @ID 
    END TRY
    BEGIN CATCH
       EXEC uspErrorHandling;
    END CATCH;
    SET NOCOUNT OFF;
END;

GO

