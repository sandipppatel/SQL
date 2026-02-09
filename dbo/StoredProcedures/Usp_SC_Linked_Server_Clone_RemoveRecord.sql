


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_RemoveRecord]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@LinkIDInput AS UNIQUEIDENTIFIER = NULL,
@TableName VARCHAR(255) = NULL
,@CompanyID INT=1
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT;
		DECLARE @ID INT=0
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		-- Step 2: If linked server exists, perform MERGE operation
		 IF (@TableName='CandidateProfileImage')
			BEGIN
				DELETE FROM CandidateProfileImage 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF (@TableName='CandidatePreferredCommunication')
			BEGIN
				DELETE FROM CandidatePreferredCommunication 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;  
			END
		ELSE IF (@TableName='CandidateAlternatePointOfContact')
			BEGIN				
				DELETE FROM CandidateAlternatePointOfContact 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF (@TableName='CandidateVoluntaryDisclosureTxn')
			BEGIN
				DELETE FROM CandidateVoluntaryDisclosureTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF (@TableName='CandidateJobSearchPriority')
			BEGIN
				DELETE FROM CandidateJobSearchPriority 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF (@TableName='CandidateTravel')
			BEGIN
				DELETE FROM CandidateTravel 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateMiscellaneousLinksTxn')
			BEGIN
				DELETE FROM CandidateMiscellaneousLinksTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateEducationTxn')
			BEGIN
				DELETE FROM CandidateEducationTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateJobtypeTxn')
			BEGIN
				DELETE FROM CandidateJobtypeTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateCategoryTxn')
			BEGIN
				DELETE FROM CandidateCategoryTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateWorkTypeTxn')
			BEGIN
				DELETE FROM CandidateWorkTypeTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateDesiredJobTitleTxn')
			BEGIN
				DELETE FROM CandidateDesiredJobTitleTxn 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;	
			END
		ELSE IF( @TableName='CandidateRelocation')
			BEGIN
				DELETE FROM CandidateRelocation 
				WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;
			END
		ELSE IF(@TableName='CandidateAwardsAndCertificatesTxn')
			BEGIN
					DELETE FROM CandidateAwardsAndCertificatesDocument 
					WHERE CandidateAwardsAndCertificatesTxnID IN(select CandidateAwardsAndCertificatesTxnID FROM CandidateAwardsAndCertificatesTxn 
					WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID);	

					DELETE FROM CandidateAwardsAndCertificatesTxn 
					WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;	
  
			END
		ELSE IF(@TableName='SubmissionResume')
			BEGIN

				DELETE FROM SubmissionResume 
					WHERE LinkID = @LinkIDInput AND CandidateID=@CandidateID;	
			END
		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

