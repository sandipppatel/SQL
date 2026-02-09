
CREATE PROCEDURE [Beta_usp_IU_IntensityDetailSelection]
-- =============================================
-- Author		: Haresh Kyada
-- Created On	: 11/26/2018
-- Description	: Beta_usp_IU_IntensityDetailSelection
@IntensityDetailID INT = 0
,@SelectionID INT = 0
,@IntensityMasterID INT = NULL
,@UserID INT = 0
,@ResumeStatus INT = 0
,@IntensityComment VARCHAR(500) = NULL
,@CommentDate DATETIME = NULL
,@CommentBy INT = 0
,@CompanyID TINYINT = 0
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		DECLARE @url VARCHAR(1000)=NULL
		SELECT @url=KeyValue from AppConfig where KeyText='SiteURL' AND CompanyID=@CompanyID


			
		INSERT INTO [dbo].IntensityDetailSelection
			(
			SelectionID,
			IntensityMasterID,
			UserID,
			ResumeStatus,
			IntensityComment,
			CommentDate,
			CommentBy,
			CompanyID
			)
		VALUES
			(
			@SelectionID,
			@IntensityMasterID,
			@UserID,
			@ResumeStatus,
			@IntensityComment,
			GETDATE(),
			@CommentBy,
			@CompanyID
			)
				SET @ID = IDENT_CURRENT('IntensityDetailSelection')
				
		--Resume reviewd by cloud notification start
		INSERT INTO [dbo].CloudNotification
			(IsSend,
			 UserID,
			 CandidateID,
			 CandidateName,
			 RequirementID,
			 RequirementCode,
			 NotificationRequestDateTime,
			 NotificationID,
			 NotificationOpenUrl,
			 CompanyID
			)

	SELECT 	0,
			rut.UserID,	
			cm.CandidateID,
			NULLIF(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),'') AS CandidateName,
			RM.RequirementID,
			RM.RequirementCode,
			GetDate(),
			15
			,@url +'/Stages/ViewSubmissionDetails?selid='+rtrim(ltrim(str(@SelectionID))) + '&cid='+ rtrim(ltrim(str(s.CandidateID)))+ '&rid='+ rtrim(ltrim(str(s.RequirementID)))+ '&aid=3'
			--,@url +'/Stages/Submission/' + rtrim(ltrim(str(stxn.SubmissionID))) + '?selid='+rtrim(ltrim(str(@SelectionID))) + '&cid='+ rtrim(ltrim(str(s.CandidateID)))+ '&rid='+ rtrim(ltrim(str(s.RequirementID)))+ '&aid=3' -- Nipul- 04-Sep-2019
			,@CompanyID
		FROM IntensityDetailSelection IDS WITH (NOLOCK)
			LEFT OUTER JOIN IntensityMaster IM WITH (NOLOCK) ON IDS.IntensityMasterID = IM.IntensityMasterID
			LEFT OUTER JOIN Selection S WITH (NOLOCK) ON IDS.SelectionID = S.SelectionID
			inner join MultipleSelection ms with(nolock) on ms.SelectionID=s.SelectionID and ms.ActionTaken=3 -- Nipul- 04-Sep-2019
			inner join SubmissionTXN stxn with(nolock) on stxn.MultipleSelectionID=ms.MultipleSelectionID -- Nipul- 04-Sep-2019
			LEFT OUTER JOIN RequirementMaster RM WITH (NOLOCK) ON s.RequirementID = RM.RequirementID
			LEFT OUTER JOIN CandidateMaster CM WITH (NOLOCK) ON S.CandidateID = CM.CandidateID
			LEFT OUTER JOIN UserMaster UM1 WITH (NOLOCK) ON IDS.CommentBy = UM1.UserID
			inner join RequirementAssignTxn RUT WITH (NOLOCK) ON RUT.RequirementID = RM.RequirementID
			and rut.IsRequirementAssignedActive=1

		WHERE IntensityDetailID=@ID
		

		--end resume reviewd

		
		SELECT @ID

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

