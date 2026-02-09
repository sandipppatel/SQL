
CREATE PROCEDURE[USP_SC_jobSeeker_IU_CandidateRequirementActivityTxn] 
-- =============================================
/*
Author		 :	Haresh Kyada
Created date :	02 JUNE 2023
Description  :	Insert Or update Support provider Requirement Activity
Parameter	 :	EXEC [USP_SC_jobSeeker_IU_CandidateRequirementActivityTxn] 6
*/
-- =============================================
@CandidateRequirementActivityTxnID INT=0,
@RequirementID INT= 0,
@CandidateID INT = 0,
@JobActivityTypeID INT=0
AS
    BEGIN
        BEGIN TRY
          SET NOCOUNT ON;
			IF(@CandidateRequirementActivityTxnID=0)
				BEGIN
					IF NOT EXISTS(SELECT 1 FROM CandidateRequirementActivityTxn WITH(NOLOCK) 
							WHERE CandidateID=@CandidateID 
							AND RequirementID=@RequirementID 
							AND JobActivityTypeID =@JobActivityTypeID)
						BEGIN
							INSERT INTO CandidateRequirementActivityTxn(
								 CandidateID
								,RequirementID
								,JobActivityTypeID
								,JobActivityDate
								,CompanyID)
							VALUES(
								  @CandidateID
								  ,@RequirementID
								  ,@JobActivityTypeID
								  ,GETDATE(),
								  1)
							   select 1
						END
					ELSE
						BEGIN
							IF(@CandidateRequirementActivityTxnID=0 AND @JobActivityTypeID=2) -- save job update to unsave
								BEGIN
					
									DELETE FROM CandidateRequirementActivityTxn WHERE CandidateID=@CandidateID
										AND RequirementID=@RequirementID
										AND JobActivityTypeID=@JobActivityTypeID
									select 2
								END
						END
				END
			ELSE IF(@CandidateRequirementActivityTxnID>0 AND @JobActivityTypeID=2) -- save job update to unsave
				BEGIN
					
					DELETE FROM CandidateRequirementActivityTxn WHERE CandidateRequirementActivityTxnID =@CandidateRequirementActivityTxnID
					select 2
				END				
        END TRY
        BEGIN CATCH
            EXEC uspErrorHandling;
			select -1
        END CATCH;
    END;

GO

