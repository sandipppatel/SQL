CREATE PROCEDURE [Beta_Usp_Service_CandidateCampaign]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 27-Nov-2019
-- Description	: Update Profile By Candidate 
-- Parameters	: Exec [Beta_Usp_Service_CandidateCampaign] 
-- =============================================
-- Add the parameters for the stored procedure here		
	   	  	 
AS
BEGIN
	BEGIN TRY	
	SET NOCOUNT ON;
	

	IF OBJECT_ID('tempdb..#TmpCandidate')IS NOT NULL
		BEGIN
			DROP TABLE #TmpCandidate
		END

		DECLARE @EmailToCandidateID INT= 0,@SiteUrl Varchar(250) = NULL 



			SELECT   TOP 100 ROW_NUMBER() OVER(ORDER BY CM.CandidateID) CNo
					,CM.CandidateID
					,ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),EMAIL)AS CandidateName
					,CM.Email,CM.CompanyID
				INTO #TmpCandidate FROM CandidateMaster CM WITH(NOLOCK)
			WHERE CAST(CM.CreatedDate AS DATE) BETWEEN CAST('04-01-2018' AS DATE) AND CAST('04-30-2019' AS DATE)
					AND CM.ModifiedDate < DATEADD(month, -6, GETDATE())
					AND Not EXISTS(Select 1 From CandidateFlag CF WITH(NOLOCK) Where CF.CandidateID = CM.CandidateID AND CF.FlagID IN(8,11,14,19))
					AND NOT EXISTS(Select 1 from EmailToCandidateTxn ECTxn WITH(NOLOCK)   
						  INNER JOIN EmailToCandidate ETC WITH(NOLOCK) ON  ETC.EmailToCandidateID = ECTxn.EmailToCandidateID
							 WHERE ECTxn.CandidateID = CM.CandidateID AND ETC.EmailSentTypeID = 13)
					AND (CM.Email IS NOT NULL AND CM.Email != '') 

			--SELECT * FROM #TmpCandidate
			DECLARE @GEmailBody varchar(max) = null , @GEmailTitle varchar(100) = null;
			SELECT @GEmailBody = ViewContent, @GEmailTitle = ViewName
			FROM ViewMaster WITH (NOLOCK)
			WHERE ViewPath = '/Views/MailTemplate/CandidateProfileUpdateNotification.cshtml';


			SELECT @SiteUrl = KeyValue FROM AppConfig
			WHERE KeyText LIKE 'Career.ProfileUpdate.Url'


			DECLARE @min INT= 1, @Max INT  = (SELECT COUNT(1) FROM #TmpCandidate)
			WHILE @min <= @Max
			BEGIN			 
					INSERT INTO [dbo].[EmailToCandidate]
			                ([FromEmailID],
			                [EmailTo],
			                [EmailSubject],
			                [EmailBody],
			                [EmailSentDate],
			                [EmailSentTypeID],
			                [RequirementID],
			                [UserID],
			                [CompanyID]
			                )
					SELECT 1,
						  Email,
						  @GEmailTitle, 
						  REPLACE(REPLACE(@GEmailBody, '#CandidateName#', ISNULL(CandidateName,'')), '#UserLoginURL#', @SiteUrl),
						  GETDATE(),
						  13,
						  NULL,
						  55,
						  CompanyID
					From #TmpCandidate
					WHERE CNo = @min
					  

				       SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');

					   IF @EmailToCandidateID > 0
							BEGIN
								INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID,CompanyID)  
								Select @EmailToCandidateID, CandidateID, CompanyID 
									   From #TmpCandidate WHERE CNo = @min
							                      
								EXEC Beta_usp_IU_Replica_EmailToCandidate
								    @EmailToCandidateID;
				            END;
					 
				SET @min = @min + 1;
			END
	 
	SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

