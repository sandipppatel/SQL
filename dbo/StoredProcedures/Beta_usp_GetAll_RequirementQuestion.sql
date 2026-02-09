CREATE PROCEDURE [Beta_usp_GetAll_RequirementQuestion]
-- =============================================
--	Author : Shailesh Desai
--	Create date : 08-Sept-2020
--	Description : Get All question on requirement level
--	EXEC Beta_usp_GetAll_RequirementQuestion 1,20,42449,1
-- =============================================	
@PageNo INT = 1
,@PageSize INT = 10
,@RequirementID INT=NULL
,@CompanyID TINYINT = NULL	

AS
BEGIN
	BEGIN TRY
		-- SET NOCOUNT ON added to prevent extra result sets from
		SET NOCOUNT ON;
		IF (@PageSize = 0)
			BEGIN
				SELECT @PageSize = Count(0)				  				
				FROM RequirementQuestion RQ WITH(NOLOCK)
					INNER JOIN RequirementQuestionTxn RQT WITH(NOLOCK) 
							ON RQT.RequirementQuestionID = RQ.RequirementQuestionID
					INNER JOIN QuestionBank QB WITH(NOLOCK) 
							ON QB.QuestionID = RQT.QuestionID
					WHERE RQ.RequirementID = @RequirementID
					AND RQ.CompanyID = @CompanyID
			END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize

		SELECT
				QB.QuestionID
				,QB.QuestionText
				,RQT.RequirementQuestionTxnID	
				,COUNT(0) OVER () AS TotalCount 			
		FROM RequirementQuestion RQ WITH(NOLOCK)
		INNER JOIN RequirementQuestionTxn RQT WITH(NOLOCK) 
				ON RQT.RequirementQuestionID = RQ.RequirementQuestionID
		INNER JOIN QuestionBank QB WITH(NOLOCK) 
				ON QB.QuestionID = RQT.QuestionID
		WHERE RQ.RequirementID = @RequirementID


		ORDER BY RQ.RequirementID DESC 

		Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.uspErrorHandling
	END CATCH;
END

GO

