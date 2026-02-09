
CREATE PROCEDURE [usp_SC_Get_ScannedJobDetailsByJobCollectionID]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 23-Mar-2022
-- Description	: Get JobDetails on passing JobCollectionID
-- EXEC Command : Exec [usp_SC_Get_ScannedJobDetailsByJobCollectionID] 6725569
-- Updated : Suchit Khunt	

-- Revised History:
--  Name : Vishakha thorave
--	Date : 05/02/2022
--	DESC :To get the EAI Score added one column				
-- =============================================
 @JobCollectionID INT = 0
AS
BEGIN
	BEGIN TRY
	  SET NOCOUNT ON;

		 SELECT 
			JC.JobCollectionID,
			JC.Client,
			JC.JobTitle AS JobTitleText,
			JC.Source,
			JC.Location,
			JC.ZipCode ZIPCode,
			JC.JobDescription,
			JC.CreatedDate,
			JCS.PAI AS JAI,
			JCS.LAI,
			JCS.EAI AS EAI,
			JCS.ScoreDate,
			DATEDIFF(day,JC.CreatedDate , GetDate()) as NoOfDays,
			CONVERT(VARCHAR, SR.StartDateUtc ,107) AS EAIScoreDate,
			COALESCE ((select top 1 1  from JobPostTxn WITH (NOLOCK)
				        where JobCollectionID = JC.JObCollectionID and TalentChannelID = 2),0) IsPostedSourceAbled,
		    COALESCE ((select top 1 1  from JobPostTxn WITH (NOLOCK) 
				        where JobCollectionID = JC.JObCollectionID and TalentChannelID = 3),0)  IsPostedSourcePros,
			COALESCE((SELECT COUNT(1)ScannedEditCount FROM ScannedViewJob SVJ WITH(NOLOCK)
                       WHERE JobcollectionID  =JCS.JobCollectionID
                       GROUP BY JobCollectionID),0) ScannedEditCount,
			COALESCE((SELECT COUNT(1) ScannedCreditCount FROM ScannedViewJob SVJ WITH(NOLOCK)
						WHERE ModifyClick = 0 and JobcollectionID = JCS.JobCollectionID
						GROUP BY JobCollectionID),0) ScannedCreditCount		
		 FROM JobCollection JC WITH(NOLOCK)
		 LEFT JOIN JobCollectionScore JCS WITH(NOLOCK) ON JCS.JobCollectionID = JC.JobCollectionID
		 left join JobCollectionSurveyTxn JS WITH (NOLOCK) on JS.JobCollectionID =JC.JobcollectionID
         left join SurveyResponse SR WITH (NOLOCK) on SR.SurveyResponseId =JS.SurveyResponseID
		 WHERE JC.JobCollectionID = @JobCollectionID

	  SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
    END CATCH;
END

GO

