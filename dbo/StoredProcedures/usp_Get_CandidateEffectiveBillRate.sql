
CREATE PROCEDURE [usp_Get_CandidateEffectiveBillRate]
	-- =============================================
	-- Author		: Sandip Patel	  
	-- Create date	: 16-03-2017
	-- Description	: CandidateEffectiveBillRate for individual CandidateEffectiveBillRateID
	--Parameters	: Exec [Usp_Get_CandidateEffectiveBillRate] @CandidateEffectiveBillRateID=1
	-- =============================================
	
	@CandidateEffectiveBillRateID  INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT CandidateEffectiveBillRateID,
				CEBR.EmploymentMasterID,
				CEBR.[QBTPayRollTypeID],
				QBTPR.[QBTPayRollTypeText],
				CEBR.EffectiveBillRate,
				CEBR.EffectivePayRate,
				CEBR.EffectiveDate,
				Notes = null,
				CEBR.ClientID,
				CEBR.EmploymentOATXNID,
				EM.EmployeeName,
				EM.EmployeeId,
				EM.WeeklyPayroll,
				EM.IsSalaried,
				IsStatus = (Select TOP 1 IsStatus from CandidateEffectiveBillRateCommentTxn T WITH(NOLOCK) Where T.CandidateEffectiveBillRateID = CEBR.CandidateEffectiveBillRateID ORDER BY T.CandidateEffectiveBillRateCommentID DESC)
		FROM CandidateEffectiveBillRate CEBR WITH(NOLOCK)
		  INNER JOIN [dbo].[QBTPayRollTypeMaster] QBTPR WITH(NOLOCK) ON QBTPR.QBTPayRollTypeID = CEBR.QBTPayRollTypeID
		  INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = CEBR.EmploymentMasterID
		WHERE CEBR.CandidateEffectiveBillRateID = @CandidateEffectiveBillRateID
		ORDER BY CEBR.[QBTPayRollTypeID]


		SELECT  CCT.CreatedDate AS CandidateBillRateHistoryDate,
				CCT.EffectiveBillRate AS CandidateBillRateHistoryAmount,
				CCT.EffectivePayRate AS CandidatePayRateHistoryAmount,
				UM.DisplayUserName AS UserName,
				CCT.Notes AS Comment,
				CCT.EffectiveDate
		FROM  CandidateEffectiveBillRateCommentTxn CCT WITH(NOLOCK)
				Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = CCT.CreatedBy
		WHERE CandidateEffectiveBillRateID = @CandidateEffectiveBillRateID
		ORDER BY CandidateEffectiveBillRateCommentID DESC

		SET NOCOUNT OFF;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

