


CREATE PROCEDURE [Beta_usp_GetAll_RangamCaresSurveyCandidateRepliedWith]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 17-9-2019
-- Description	: Get All the candidates who has filled Rangam Cares Surevy
-- Parameters	: Exec [Beta_usp_GetAll_RangamCaresSurveyCandidateRepliedWith] 1,1,20,'','RepliedDate',0,13
--Comments : ActionID=13 Onboarding Survey
					
-- =============================================
 -- Parameters for SurveyOfferedAnswer Table
 --@CandidateID int =0 ,
----DECLARE
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 0
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'RepliedDate'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	, @ActionID int = 0
	
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ActionMaster where CompanyID=1
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize
		
		SELECT  DISTINCT CRW.CandidateID, CAST(CRW.RepliedDate as DATE) as RepliedDate,ISNULL(CRW.IsSurveyApproved,0) as IsSurveyApproved,ISNULL(CRW.IsDisplayOnTestimonial,0) as IsDisplayOnTestimonial,CRW.CaseMasterID,RCM.RCTeamMemberID,UM.DisplayUserName,
		ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,
		Comments= ( Select STUFF((
						  Select ','+ ISNULL(CAST(CR.CaseMasterID AS VARCHAR(5)),'')+' |'+( 
			 SELECT STUFF((SELECT ' Q. '+  (SQ1.QuestionText) +CHAR(10) +' Ans: '+ ISNULL( (SOA1.OfferedAnswerText),ISNULL( (CRW1.RepliedWithOtherText),''))+CHAR(10)
										 FROM SurveyQuestion SQ1 WITH (NOLOCK)
										 LEFT JOIN CandidateRepliedWith CRW1 WITH (NOLOCK) ON CRW1.SurveyQuestionID=SQ1.SurveyQuestionID
										 LEFT JOIN SurveyQuestionAction SQA1 WITH (NOLOCK) ON  CRW1.SurveyQuestionID=SQA1.SurveyQuestionID
										 LEFT JOIN SurveyOfferedAnswer SOA1 WITH (NOLOCK) ON SOA1.SurveyOfferedAnswerID=CRW1.SurveyOfferedAnswerID
										 WHERE CRW1.CandidateID=CC.CandidateID and CAST(CRW.RepliedDate  AS DATE) = CAST(CRW1.RepliedDate  AS DATE)
										 FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0)))
				FROM CandidateRepliedWith CR WITH (NOLOCK)
				LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON  CR.SurveyQuestionID=SQA.SurveyQuestionID
				Where CR.CandidateID = CC.CandidateID AND SQA.ActionID=13 AND CR.CompanyID=1
				    AND CR.CaseMasterID = CRW.CaseMasterID
				 GROUP BY CONVERT(VARCHAR(10),CR.RepliedDate,101), CR.CaseMasterID
				
				    FOR XML PATH('')
				),1,1,'')
				    ),

			
		 TotalCount = (SELECT COUNT(DISTINCT CRW.CaseMasterID) FROM SurveyQuestion SQ WITH (NOLOCK)
						LEFT JOIN CandidateRepliedWith CRW WITH (NOLOCK) ON CRW.SurveyQuestionID=SQ.SurveyQuestionID
						LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON  CRW.SurveyQuestionID=SQA.SurveyQuestionID
						WHERE SQA.ActionID=@ActionID AND CRW.CompanyID=@CompanyID)
		
					FROM CandidateRepliedWith CRW WITH (NOLOCK)
					LEFT JOIN SurveyQuestion SQ WITH (NOLOCK) ON SQ.SurveyQuestionID=CRW.SurveyQuestionID
					LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON  CRW.SurveyQuestionID=SQA.SurveyQuestionID
					LEFT JOIN vw_CandidateBasicDetail CC WITH (NOLOCK) ON CC.CandidateID=CRW.CandidateID
					LEFT JOIN RCCaseMaster RCM WITH (NOLOCK) ON  RCM.CaseMasterID=CRW.CaseMasterID
					LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=RCM.RCTeamMemberID
					WHERE SQA.ActionID=@ActionID AND CRW.CompanyID=@CompanyID
					AND (
					((
						@SearchString <> ''
						AND @SearchString IS NOT NULL
						)
					AND CandidateName LIKE '%' + @SearchString + '%')
				
				OR (
					(
						@SearchString IS NULL
						OR @SearchString = ''
						)
					AND (1 = 1)
					))
						ORDER BY CAST(CRW.RepliedDate as DATE) DESC

	SET NOCOUNT OFF;
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

