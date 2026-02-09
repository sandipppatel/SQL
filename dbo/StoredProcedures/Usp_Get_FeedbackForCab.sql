
CREATE PROCEDURE [dbo].[Usp_Get_FeedbackForCab]
-- =============================================
-- Author: Riyaz
-- Create date	: 27-Jan-16
-- Description	: Feedback for individual FeedBackID
--Parameters	: Exec [Usp_Get_FeedbackForCab] @FeedBackID=63
-- =============================================
@FeedBackID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
				DECLARE @riskAnalysisID INT = 0 
				--For Go live date - next tuesday
				DECLARE @NextTuesdayID INT;
				SET @NextTuesdayID = 3; -- Next Tuesday
				---------------------------------------
      SELECT fb.FeedBackID,
             fb.CreatedBy,
             CreateDate = CONVERT( VARCHAR(20), fb.CreateDate, 101),
             fb.Description,
             fb.Reason,
             fb.Implicationofnoaction,
             um.DisplayUserName,
             fm.FeedbackTypeText as FeedbackTypeText,
			 ra.Implementation,
             ra.UnitTesting,
			 ra.Migration,
             ra.RegressionTesting,
             ra.RiskAnalyisID,
             ra.RiskAnalysisComment,
             --case when fs.FeedbackStatus is null then 'In Review by Technical Team' else fs.FeedbackStatus end as FeedbackStatus,
			FeedbackStatus = (Select FeedbackStatus FROM FeedbackStatus WHERE FeedbackStatusID = fb.FeedbackStatusID),
            --case when fs.FeedbackStatusID is null then '2' else fs.FeedbackStatusID end as FeedbackStatusID,
			CASE WHEN fb.FeedbackStatusID = 1 THEN '2' ELSE fb.FeedbackStatusID end as FeedbackStatusID,
				--fs.FeedbackStatusID,
				ra.NumberOfTeamMembers,
			ExpectedStartDate = CONVERT( VARCHAR(20),ra.ExpectedStartDate,101),
			st.SeverityType,
			ExpectedEndDate = CONVERT( VARCHAR(20),ra.ExpectedEndDate,101),
			ExpectedGoLiveDate = CASE WHEN ra.ExpectedGoLiveDate is not null Or ra.ExpectedGoLiveDate <> '' THEN 
									CONVERT( VARCHAR(20),ra.ExpectedGoLiveDate,101)
								ELSE
									CONVERT( VARCHAR(20), DATEADD(DAY, (DATEDIFF(DAY, ((@NextTuesdayID + 5) % 7), ra.ExpectedEndDate) / 7) * 7 + 7, ((@NextTuesdayID + 5) % 7)), 101)								
								END,
			ActualReleaseDate = CONVERT( VARCHAR(20),ra.ActualReleaseDate,101),
			ra.Comments,			
			CASE WHEN ra.IsReleaseOnTime IS NULL THEN '1' ELSE ra.IsReleaseOnTime END AS IsReleaseOnTime
				--raf.[FileName] AS RiskAnalysisFileName
     FROM Feedback AS fb WITH (NOLOCK)
			   LEFT JOIN FeedbackTypeMaster fm on fm.FeedbackTypeID=fb.FeedbackTypeID
               LEFT JOIN RiskAnalysis AS ra WITH (nolock) ON fb.FeedBackID = ra.FeedbackID
			   --LEFT JOIN RiskAnalysisFileTxn AS RAF WITH (NOLOCK) ON ra.RiskAnalyisID = RAF.RiskAnalyisID
               LEFT JOIN FeedbackStatus AS fs WITH (nolock) ON fs.FeedbackStatusID = ra.FeedbackStatusID
               LEFT JOIN UserMaster um ON um.UserID = fb.CreatedBy
               LEFT JOIN FeedbackTypeMaster AS ft ON ft.FeedbackTypeID = fb.FeedbackTypeID
			   LEFT JOIN SeverityTypeMaster as st on st.SeverityTypeID=fb.SeverityTypeID
	 WHERE fb.FeedbackID = @FeedBackID;

	SELECT @riskAnalysisID = RiskAnalyisID FROM RiskAnalysis WHERE FeedbackID = @FeedBackID

	SELECT 
				UM.UserID, UM.DisplayUserName,
				case when  CAT.IsApproved=1 then 1 
				else case when CAT.IsDisApprove=1 then 2 
				else case when CAT.IsTBD=1 then 3 
				else case when CAT.IsNotPresent=1 then 4
				end
				end
				end
				end as SelectedStatusID,
				CAT.CabApproveTxnID
	FROM UserMaster UM
			LEFT JOIN CabApproveTxn CAT ON CAT.UserID = UM.UserID AND CAT.RiskAnalysisID = @riskAnalysisID
			LEFT JOIN RiskAnalysis RA ON CAT.RiskAnalysisID = RA.RiskAnalyisID 
            LEFT JOIN Feedback FB ON FB.FeedBackID = RA.FeedbackID 
	WHERE UM.UserID  in 
	(2,8,12,347,362,432,1078) ORDER BY UM.DisplayUserName ASC
	--WHERE UM.UserID  in (12,2,347,444,8,432,7,93,1078)

	SELECT	FeedbackByAnotherUser.FeedbackByAnotherUserID,
			FeedbackByAnotherUser.FeedbackID,
			FeedbackByAnotherUser. CreatedDate,
			FeedbackByAnotherUser.CreatedBy,
			UserMaster.DisplayUserName,
            FeedbackByAnotherUser.YourComment 
	FROM FeedbackByAnotherUser WITH(NOLOCK) inner join UserMaster on UserMaster.UserID=FeedbackByAnotherUser.CreatedBy
    WHERE  FeedbackByAnotherUser.FeedBackID = @FeedBackID

	Select FeedbackCabStatusLogID
					,fsl.FeedbackID
					,fsl.FeedbackStatusID
					,fs.FeedbackStatus
					,CreatedBy
					,fsl.CreatedDate
					,FUM.DisplayUserName
From FeedbackCabStatusLog fsl
			INNER JOIN FeedbackStatus AS fs WITH (nolock) ON fs.FeedbackStatusID = fsl.FeedbackStatusID
			INNER JOIN UserMaster FUM WITH (nolock) ON FUM.UserID = fsl.CreatedBy
			 WHERE fsl.FeedbackID = @FeedBackID

		  IF @riskAnalysisID <> 0
			 BEGIN 
				SELECT RiskAnalyisFileTxnID,
					   RiskAnalyisID,
					   [FileName],
					   FileType,
					   FileExtension,
					   FileContent
				FROM RiskAnalysisFileTxn 
				WHERE RiskAnalyisID = @riskAnalysisID
			 END

			

         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

