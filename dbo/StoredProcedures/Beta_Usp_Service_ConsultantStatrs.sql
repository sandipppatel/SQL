

CREATE PROCEDURE [dbo].[Beta_Usp_Service_ConsultantStatrs]
-- =============================================
-- Author		: Shailesh Desai
-- Create date	: 07-JAN-2020
-- Description	: When Consultant First Day @ Job Email Sent @ 8:00 AM
-- Parameters	: Exec [Beta_Usp_Service_ConsultantStatrs] 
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

DECLARE @EmailToCandidateID INT= 0
	,@SiteUrlIn Varchar(250) = NULL 
	,@SiteUrlNot Varchar(250) = NULL
	,@CandidateID INT= 0
	,@UserID INT = 0

SELECT  ROW_NUMBER() OVER(ORDER BY CM.CandidateID) CNo
			,CM.CandidateID
			,CM.FirstName
			,CM.Email	
			,CM.CompanyID
			,RUT.TeamLead
			,OAM.OfferAcceptedID
		INTO #TmpCandidate 
		FROM OfferAcceptedMaster OAM WITH(NOLOCK)
			INNER JOIN OfferAcceptedTXN oTxn WITH(NOLOCK) ON oTxn.OfferAcceptedID=oam.OfferAcceptedID
			INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID=oTxn.MultipleSelectionID AND MS.ActionTaken=7
			INNER JOIN Selection SS WITH(NOLOCK) ON SS.SelectionID=MS.SelectionID
			INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=SS.CandidateID
			INNER JOIN RequirementMaster RM WITH(NOLOCK)	ON SS.RequirementID=RM.RequirementID			
			LEFT JOIN RequirementUserTxn RUT WITH(NOLOCK) ON RUT.RequirementID = RM.RequirementID			
		WHERE oam.HiringStatusID in (1,2) --stop send email service using job
			AND CAST(OAM.OfferAcceptedStartDate AS DATE) = CAST(GETDATE() AS DATE)			
			and rm.ClientID<>110

			DECLARE @min INT= 1, @Max INT  = (SELECT COUNT(1) FROM #TmpCandidate)
			WHILE @min <= @Max
				BEGIN
					DECLARE @OfferAcceptedID INT=0
					SELECT @OfferAcceptedID = OfferAcceptedID From #TmpCandidate WHERE CNo = @min
					IF (@OfferAcceptedID>0)
						BEGIN
							EXEC Beta_Usp_ConsultantStatrs_Notification_ToCandidate @OfferAcceptedID
						END

				--DECLARE @GEmailBody varchar(max) = null , @GEmailTitle varchar(100) = null;
				--SELECT @GEmailBody = ViewContent, @GEmailTitle = ViewName
				--FROM ViewMaster WITH (NOLOCK)
				--WHERE ViewPath = '/Views/MailTemplate/HiredCandidateEmailForStart.cshtml' AND CompanyID = 1;

				--SELECT @SiteUrlIn=KeyValue,@SiteUrlNot=KeyValue FROM AppConfig WHERE KeyText='SiteURL.Old' AND CompanyID = 1

				--SELECT @CandidateID = CandidateID,@UserID = TeamLead From #TmpCandidate WHERE CNo = @min

				--    DECLARE @Ext VARCHAR(5)=NULL
				--	DECLARE @CurrentUserEmail VARCHAR(255)=NULL
				--	DECLARE @CurrentUserName VARCHAR(50)=''
				--	DECLARE @LoginUserEmail VARCHAR(50)=''
				--	DECLARE @WorkPhone VARCHAR(20)=''

				--	SELECT @Ext=Extension,						
				--		@CurrentUserName=UM.DisplayUserName 
				--		,@LoginUserEmail=um.UserEmail
				--		,@WorkPhone=um.WorkPhone
				--	FROM UserMaster UM WITH(NOLOCK)
				--	INNER JOIN FromEmailMaster FM WITH(NOLOCK)
				--		ON FM.UserID=UM.UserID AND FM.IsActive=1
				--		AND FM.ClientAccountTypeID = 1 
				--	 WHERE UM.UserID=@UserID AND UM.CompanyID = 1

				--SET @GEmailBody =REPLACE(@GEmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))
				--SET @GEmailBody =REPLACE(@GEmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))
				--SET @GEmailBody =REPLACE(@GEmailBody,'#UserName#',ISNULL(@CurrentUserName,''))
				----SET @GEmailBody =REPLACE(@GEmailBody,'#UserWorkPhone#',ISNULL(@WorkPhone,''))
				--SET @GEmailBody =REPLACE(@GEmailBody,'#UserDirectPhone#',CASE WHEN @WorkPhone IS NOT NULL AND @WorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@WorkPhone ELSE '' END)

				--DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL						

				--SET @SiteUrlIn=@SiteUrlIn+'Acknowledge/CheckIn?key=';
				--SET @SiteUrlNot=@SiteUrlNot+'Acknowledge/NotCheck?key=';

				--SET @qs=LTRIM(RTRIM(STR(@CandidateID)))
				--SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))		
				--SET @SiteUrlIn=@SiteUrlIn+@encoded
				--SET @SiteUrlNot=@SiteUrlNot+@encoded

				--	INSERT INTO [dbo].[EmailToCandidate]
			 --               ([FromEmailID],
			 --               [EmailTo],
			 --               [EmailSubject],
			 --               [EmailBody],
			 --               [EmailSentDate],
			 --               [EmailSentTypeID],
			 --               [RequirementID],
			 --               [UserID],
			 --               [CompanyID]
			 --               )
				--	SELECT 1,
				--		  Email,
				--		  @GEmailTitle, 
				--		  REPLACE(REPLACE(REPLACE(@GEmailBody, '#CandidateName#', ISNULL(FirstName,Email)), '#CheckinURL#', @SiteUrlIn),'#NotURL#', @SiteUrlNot),						  
				--		  GETDATE(),
				--		  1,
				--		  NULL,
				--		  55,
				--		  CompanyID
				--	From #TmpCandidate
				--	WHERE CNo = @min					  

				--       SET @EmailToCandidateID = IDENT_CURRENT('EmailToCandidate');

				--	   IF @EmailToCandidateID > 0
				--			BEGIN
				--				INSERT INTO [dbo].[EmailToCandidateTxn](EmailToCandidateID,CandidateID,CompanyID)  
				--				Select @EmailToCandidateID, CandidateID, CompanyID 
				--					   From #TmpCandidate WHERE CNo = @min
							                      
				--				EXEC Beta_usp_IU_Replica_EmailToCandidate
				--				    @EmailToCandidateID;
				--            END;
					 
				SET @min = @min + 1;
			END
	 
	SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH

			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

