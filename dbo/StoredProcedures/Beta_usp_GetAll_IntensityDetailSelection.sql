CREATE PROCEDURE [Beta_usp_GetAll_IntensityDetailSelection]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 11/26/2018
-- Description	: Get All Record of dbo.IntensityDetailSelection
-- =============================================
@SelectionID INT = 0
,@CompanyID TINYINT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT IDS.IntensityDetailID,
				IDS.SelectionID,
				IDS.IntensityMasterID,
				IDS.UserID,
				IDS.ResumeStatus,
				ResumeStatusText=CASE WHEN Sm.SubmissionID IS NULL THEN 
					CASE WHEN IDS.ResumeStatus=0 OR IDS.ResumeStatus=3 THEN 'Reject'
					WHEN IDS.ResumeStatus=1 THEN 'Accept'
					WHEN IDS.ResumeStatus=2 THEN 'On hold'
					WHEN IDS.ResumeStatus=4 THEN 'Pending Review'
					WHEN IDS.ResumeStatus=5 THEN 'Under Review'
					WHEN IDS.ResumeStatus=6 THEN 'Ready for Submission'
					ELSE
					 'Pending Action'
					END
				ELSE
				CASE WHEN IDS.ResumeStatus=7 THEN 'Submitted' 					
					WHEN IDS.ResumeStatus=0 OR IDS.ResumeStatus=3  THEN 'Reject'
					WHEN IDS.ResumeStatus=1 THEN 'Accept'
					WHEN IDS.ResumeStatus=2 THEN 'On hold'
					WHEN IDS.ResumeStatus=4 THEN 'Pending Review'
					WHEN IDS.ResumeStatus=5 THEN 'Under Review'
					WHEN IDS.ResumeStatus=6 THEN 'Ready for Submission'
					WHEN SM.SubmissionStatus=1 AND sm.IsRTS=1 THEN 
						'Pending Action'
					ELSE					 
						'Pending Action' 
					END
				END,
				IDS.IntensityComment,
				CommentDate=FORMAT(IDS.CommentDate,'MM/dd/yyyy hh:mm:ss'),
				IDS.CommentBy,
				IM.IntensityDescription,
				ReviewBy=UMForCmt.DisplayUserName
		FROM [dbo].IntensityDetailSelection IDS WITH (NOLOCK)
			LEFT JOIN MultipleSelection MS WITH (NOLOCK)
				on MS.SelectionID=IDS.SelectionID AND Ms.ActionTaken=3
			LEFT JOIN SubmissionTXN STxn WITH(NOLOCK)
				ON STxn.MultipleSelectionID=Ms.MultipleSelectionID AND Ms.ActionTaken=3
			LEFT JOIN SubmissionMaster SM WITH(NOLOCK)
				ON Sm.SubmissionID=STxn.SubmissionID
			LEFT OUTER JOIN IntensityMaster IM WITH (NOLOCK) ON IM.IntensityMasterID = IDS.IntensityMasterID
			LEFT OUTER JOIN IntensityType IT WITH (NOLOCK) ON IT.IntensityTypeID = IM.IntensityTypeID
			LEFT OUTER JOIN UserMaster UM WITH (NOLOCK) ON IDS.UserID = UM.UserID
			LEFT OUTER JOIN UserMaster UMForCmt WITH (NOLOCK) ON IDS.CommentBy = UMForCmt.UserID			
		WHERE IDS.SelectionID = @SelectionID
			AND IDS.CompanyID=@CompanyID
		ORDER BY IntensityDetailID DESC		
		OPTION (RECOMPILE);

		SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

