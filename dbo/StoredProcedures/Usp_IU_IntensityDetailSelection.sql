CREATE PROCEDURE [Usp_IU_IntensityDetailSelection]
-- =============================================
-- Author		: Nehal
-- Created On	: 18/01/2015
-- Description	: [Usp_IU_IntensityDetailSelection]
/*
	Parameters	:
			EXEC  [dbo].[Usp_IU_IntensityDetailSelection]
				//Will provide you param soon		
*/
-- =============================================
	@IntensityDetailID INT = 0
	,@SelectionID INT = 0
	,@IntensityMasterID INT = NULL
	,@UserID INT = 0
	,@ResumeStatus INT = 0
	,@IntensityComment VARCHAR(500) = NULL
	,@CommentDate DATETIME = NULL
	,@CommentBy INT = 0
	AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT

			IF(NOT EXISTS (SELECT 1 FROM [dbo].IntensityDetailSelection Where IntensityDetailID = @IntensityDetailID)) 
				BEGIN
					INSERT INTO [dbo].IntensityDetailSelection
					(
						SelectionID,
						IntensityMasterID,
						UserID,
						ResumeStatus,
						IntensityComment,
						CommentDate,
						CommentBy
					)
					VALUES
					(
						@SelectionID,
						@IntensityMasterID,
						@UserID,
						@ResumeStatus,
						@IntensityComment,
						@CommentDate,
						@CommentBy
					)
					SET @ID = IDENT_CURRENT('IntensityDetailSelection')
				END
			ELSE
				BEGIN
					UPDATE [dbo].IntensityDetailSelection
						SET SelectionID = @SelectionID,
							IntensityMasterID = @IntensityMasterID,						
							ResumeStatus = @ResumeStatus,
							IntensityComment = @IntensityComment,
							CommentDate = @CommentDate,
							CommentBy = @CommentBy
						WHERE IntensityDetailID = @IntensityDetailID
						SET @ID = @IntensityDetailID
					END
		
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
			 NotificationOpenUrl
			)

	SELECT 	0,
			rut.UserID,	
			cm.CandidateID,
			NULLIF(CONCAT(CM.FirstName,' ',NULLIF(CONCAT(CM.LastName,' '),' ')),'') AS CandidateName,
			RM.RequirementID,
			RM.RequirementCode,
			GetDate(),
			15,
			'http://staging.sourcepros.com/Stages/SubmissionDetails?selid='+rtrim(ltrim(str(s.SelectionID)))+'&aid=3'
		FROM IntensityDetailSelection IDS WITH (NOLOCK)
			LEFT OUTER JOIN IntensityMaster IM WITH (NOLOCK) ON IDS.IntensityMasterID = IM.IntensityMasterID
			LEFT OUTER JOIN Selection S WITH (NOLOCK) ON IDS.SelectionID = S.SelectionID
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

