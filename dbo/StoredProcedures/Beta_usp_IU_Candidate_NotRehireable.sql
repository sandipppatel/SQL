

CREATE PROCEDURE [Beta_usp_IU_Candidate_NotRehireable] 
/*
	Author		:	Haresh Kyada
	Updated ON.	:	26/12/2017
	Description :	Insert/update Candidate Not Rehireable Details
	Parameter	:	Exec [dbo].[usp_IU_Candidate_NotRehireable]
					@CandidateID = 285989,
					@ClientIDs = N'1,31,180', 
					@Comment = N'Not rehireable at Horizon BCBS.',
					@Flag =1				
	exec  [dbo].[usp_Candidate_NotRehireable]
				 @CandidateID =799185,@Flag =2

*/
(@CandidateID INT = 0
,@ClientIDs VARCHAR(MAX) = NULL
,@Comment VARCHAR(500)=''
,@CompanyID TINYINT=0)--1=insert/update/delete,2-get All NotRehireable by Candidate id
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	
		DECLARE @CandidateNotRehireableID INT=0
		DECLARE @tblClients TABLE (rowId INT,ClientID INT)

		INSERT INTO @tblClients
		SELECT * FROM DelimitedSplit8K(@ClientIDs, ',')	
			
	--Insert Data in candidateNotRehireable
		
		IF NOT EXISTS (SELECT * FROM CandidateNotRehireable WITH(NOLOCK) 
				WHERE CandidateID= @CandidateID)
			BEGIN
				INSERT INTO CandidateNotRehireable(CandidateID,Comment,CompanyID)
				SELECT @CandidateID,@Comment,@CompanyID
			END
		ELSE
			BEGIN
				UPDATE  CandidateNotRehireable              
					SET Comment=@Comment
				WHERE CandidateID=@CandidateID
			END
		
		SET @CandidateNotRehireableID= (SELECT TOP 1 CandidateNotRehireableID 
			FROM CandidateNotRehireable WITH(NOLOCK)
			WHERE CandidateID=@CandidateID)
		
		--delete client exist once if not in temp
		DELETE FROM CandidateNotRehireableTxn
			WHERE CandidateNotRehireableID= @CandidateNotRehireableID
			AND ClientID NOT IN
				(SELECT ClientID FROM @tblClients)

		--insert new client in @temp
		INSERT INTO CandidateNotRehireableTxn(ClientID,CandidateNotRehireableID,NotRehireableDate,CompanyID)
          SELECT ClientID,@CandidateNotRehireableID,GETDATE(),@CompanyID
			FROM @tblClients WHERE ClientID NOT IN 
				(SELECT ClientID FROM CandidateNotRehireableTxn
					WHERE CandidateNotRehireableID= @CandidateNotRehireableID)		
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

