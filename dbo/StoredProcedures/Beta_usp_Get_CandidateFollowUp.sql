CREATE PROCEDURE [Beta_usp_Get_CandidateFollowUp] 
--Author		: Haresh
--Created On	: 17/06/2019
--Description	: get the candidate followup details on selection stages

@CompanyID TINYINT=0
,@SelectionID INT =0
,@FollowUpStage INT=0
AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	;With ee as (
	  SELECT FT.FollowUpTypeID
		,ft.FollowUpTypeText
		,FollowUpID
		,IsFollowUp
		,FollowUpCheck=CASE WHEN IsFollowUp IS NULL THEN 1 ELSE 2 END
		,cu.Comment
		,FT.FollowUpStageID
		, ROW_NUMBER() OVER(Partition BY FT.FollowUpTypeID  Order BY CU.FollowUpID desc) RN
		FROM FollowUpTypeMaster FT WITH(NOLOCK)
		LEFT JOIN CandidateFollowUp CU WITH(NOLOCK)
			ON ft.FollowUpTypeID=cu.FollowUpTypeID
			AND cu.SelectionID=@SelectionID 
			AND CU.CompanyID=@CompanyID
		WHERE FT.FollowUpStageID=@FollowUpStage
				)
		  Select * from ee Where RN = 1 


	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

