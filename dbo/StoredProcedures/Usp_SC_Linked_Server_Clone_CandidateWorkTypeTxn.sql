


CREATE PROCEDURE [Usp_SC_Linked_Server_Clone_CandidateWorkTypeTxn]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 7 DEC 2024
-- Description:	clone the candidate data
-- =============================================
@LinkID AS UNIQUEIDENTIFIER = NULL,
@CWT_LinkID UNIQUEIDENTIFIER = NULL,
@CWT_RemoteName varchar(200)=NULL,
@CompanyID INT =1    
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @CandidateID AS INT,@RemoteOptionTypeID INT;
		SELECT @CandidateID=CandidateID FROM CandidateMaster CM WITH(NOLOCK) WHERE LinkID=@LinkID AND CompanyID=@CompanyID
		SELECT @RemoteOptionTypeID=RemoteOptionTypeID FROM RemoteOptionTypeMaster
		WITH(NOLOCK) WHERE DisplayText=@CWT_RemoteName
		-- ================================================================================
		-- Candidate CategoryTxn	
		
		-- ================================================================================
		IF(@CandidateID>0 AND @RemoteOptionTypeID>0)
			BEGIN
				IF (@CWT_LinkID IS NOT NULL)
					BEGIN
						IF NOT EXISTS (SELECT TOP 1	CandidateID
							FROM CandidateWorkTypeTxn WITH (NOLOCK)
							WHERE LinkID = @CWT_LinkID AND CandidateID=@CandidateID)
							BEGIN
								INSERT INTO CandidateWorkTypeTxn (RemoteOptionTypeID,CandidateID,LinkID)
								VALUES (@RemoteOptionTypeID,@CandidateID,@CWT_LinkID );
							END;
						ELSE					
							BEGIN
								UPDATE CandidateWorkTypeTxn
								SET RemoteOptionTypeID = @RemoteOptionTypeID	
								WHERE LinkID = @CWT_LinkID AND CandidateID=@CandidateID
							END;
					END;
			END		
	END TRY
	BEGIN CATCH		
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

