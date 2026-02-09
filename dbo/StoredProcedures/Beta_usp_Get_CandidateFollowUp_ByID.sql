CREATE PROCEDURE [Beta_usp_Get_CandidateFollowUp_ByID] 
--Author		: Haresh
--Created On	: 17/06/2019
--Description	: get the candidate followup details on based on follow-up ID

@FollowUpID INT =0
,@CompanyID TINYINT=0

AS
BEGIN
  BEGIN TRY
    SET NOCOUNT ON
	;With ee as (
	  SELECT FollowUpID
			,SelectionID
			,CU.FollowUpTypeID
			,IsFollowUp
			,FollowUpCheck=CASE WHEN IsFollowUp IS NULL THEN 1 ELSE 2 END
			,Comment
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
			,CU.CompanyID
			,FTM.FollowUpTypeText
			,ROW_NUMBER() OVER(Partition BY CU.FollowUpTypeID  Order BY CU.FollowUpID desc) RN
		FROM CandidateFollowUp CU WITH(NOLOCK)
			INNER JOIN FollowUpTypeMaster FTM WITH(NOLOCK)
				ON FTM.FollowUpTypeID=CU.FollowUpTypeID
		WHERE CU.FollowUpID=@FollowUpID
			AND CU.CompanyID=@CompanyID	
						)
			 Select * from ee Where RN = 1 

	SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

