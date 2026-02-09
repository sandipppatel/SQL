

CREATE PROCEDURE  [Usp_SC_JobSeeker_IU_Address]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 13th SEPT 2022
-- Description	: Insert or update Candidate Address
-- Parameters	: Exec [Usp_SC_JobSeeker_IU_Address] 
-- =============================================
@CompanyID INT=1
,@CandidateID INT =0	 
,@Address1 VARCHAR(200)=NULL
,@Address2  VARCHAR(200)=NULL
,@ZIPCodeID INT = 0
,@AddressID INT OUTPUT	  
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		
		DECLARE @ID INT=0
			
		SELECT @ID=AddressID FROM CandidateContactTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID
		IF(@ZIPCodeID>0)
			BEGIN
				EXEC Usp_SC_IU_AddressMaster 
					 @Address1
					,@Address2
					,@ZIPCodeID
					,@ID
					,@CompanyID
					,@AddressID OUTPUT

				IF(@AddressID<>0 AND NOT EXISTS (SELECT 1 FROM CandidateContactTxn WITH(NOLOCK) WHERE CandidateID=@CandidateID))
					BEGIN
						INSERT INTO CandidateContactTxn(AddressID,CandidateID)  
						VALUES (@AddressID,@CandidateID) 
					END
			END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

