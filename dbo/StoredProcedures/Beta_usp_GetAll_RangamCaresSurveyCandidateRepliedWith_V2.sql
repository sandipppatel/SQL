

CREATE PROCEDURE [Beta_usp_GetAll_RangamCaresSurveyCandidateRepliedWith_V2]
-- =============================================
-- Author		: Sweta Rana
-- Create date	: 17-9-2019
-- Description	: Get All the candidates who has filled Rangam Cares Surevy
-- Parameters	: Exec [Beta_usp_GetAll_RangamCaresSurveyCandidateRepliedWith] 1,1,20,'','RepliedDate',0,13
--Comments : ActionID=13 Onboarding Survey
--DECLARE
-- =============================================
-- Parameters for SurveyOfferedAnswer Table
--@CandidateID int =0 ,
	@CompanyID tinyint=1
	,@PageNo INT = 1
	,@PageSize INT = 1000
	,@SearchString VARCHAR(100) = NULL
	,@OrderBy VARCHAR(50) = 'RepliedDate'
	,@SortBy BIT = 0 --Asc=0 ,desc=1
	, @ActionID int = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		DECLARE @SurveyMasterID int = (Select KeyValue from  AppConfig WITH (NOLOCK) where KeyText = 'Survey.RangamCaresSurvey' AND CompanyID = 1)

	IF (@PageSize = 0)
		BEGIN
			SELECT @PageSize = Count(0)
			FROM ActionMaster WITH (NOLOCK) where CompanyID=1
		END

		DECLARE @firstRecord INT

		SET @firstRecord = (@pageNo - 1) * @pageSize
		
		SELECT  DISTINCT SR.MemberId AS CandidateID, CAST(SR.StartDateUtc as DATE) as RepliedDate,0 as IsSurveyApproved,0 as IsDisplayOnTestimonial,CSCMT.CaseMasterID,RCM.RCTeamMemberID,UM.DisplayUserName,
		ISNULL(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),CC.Email)AS CandidateName,
		Comments= ( Select STUFF((
						  Select ','+ ISNULL(CAST(CSCMT2.CaseMasterID AS VARCHAR(5)),'')+' |'+( 
			 SELECT STUFF((SELECT ' Q. '+  (SQM1.QuestionText) +CHAR(10) +' Ans: '+ ISNULL( (SAM1.AnswerText),ISNULL( (srt1.OtherResponse),''))+CHAR(10)
										 FROM SurveyQuestionMaster SQM1 WITH (NOLOCK)
										 LEFT JOIN SurveyResponseTxn SRT1 WITH (NOLOCK) ON SRT1.SurveyQuestionMasterID = SQM1.SurveyQuestionMasterID
										 LEFT JOIN SurveyResponse SR1 WITH (NOLOCK) ON SR1.SurveyResponseID = SRT1.SurveyResponseId
										 LEFT JOIN CandidateSurveyTxn cst1 WITH (NOLOCK) ON cst1.SurveyResponseID = SRT1.SurveyResponseId
										 LEFT JOIN CandidateSurveyCaseMasterTxn cscmt1 WITH (NOLOCK) ON cscmt1.CandidateSurveyTxnID = cst1.CandidateSurveyTxnID
										-- LEFT JOIN SurveyQuestionAction SQA1 WITH (NOLOCK) ON  SRT1.SurveyQuestionMasterID = SQA1.SurveyQuestionID
										 LEFT JOIN SurveyAnswerMaster SAM1 WITH (NOLOCK) ON SAM1.SurveyAnswerMasterID = SRT1.SurveyAnswerMasterID
										 WHERE SR1.MemberId = CC.CandidateID and CAST(SR2.StartDateUtc  AS DATE) = CAST(SR1.StartDateUtc  AS DATE)
											 AND cscmt1.CaseMasterID = CSCMT2.CaseMasterID
											 AND SR1.SurveyMasterID = @SurveyMasterID
											 --AND SQA1.ActionID=@ActionID
										 FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, SPACE(0))
										)
				FROM SurveyResponse SR2 
				LEFT JOIN CandidateSurveyTxn CST2 WITH (NOLOCK) ON  CST2.SurveyResponseID = SR2.SurveyResponseID
				LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT2 WITH (NOLOCK) ON  CST2.CandidateSurveyTxnID = CSCMT2.CandidateSurveyTxnID
				LEFT JOIN RCCaseMaster RCM2 ON  RCM2.CaseMasterID = CSCMT.CaseMasterID
				--LEFT JOIN SurveyQuestionAction SQA2 WITH (NOLOCK) ON  CR2.SurveyQuestionID=SQA2.SurveyQuestionID
				Where SR2.MemberId = CC.CandidateID 
					 --  AND SQA2.ActionID=@ActionID
					   --AND SR2.CompanyID=@CompanyID
					   AND CSCMT2.CaseMasterID = RCM2.CaseMasterID
				 GROUP BY CAST(SR2.StartDateUtc  AS DATE), CSCMT2.CaseMasterID
				
				    FOR XML PATH('')
				),1,1,'')
				    ),

			
		 TotalCount = (SELECT COUNT(DISTINCT CSCMT.CaseMasterID) FROM SurveyQuestionMaster SQM WITH (NOLOCK)
						LEFT JOIN SurveyResponseTxn SRT WITH (NOLOCK) ON SRT.SurveyQuestionMasterID = SQM.SurveyQuestionMasterID
						LEFT JOIN SurveyResponse SR WITH (NOLOCK) ON SRT.SurveyResponseId = SR.SurveyResponseId
						LEFT JOIN CandidateSurveyTxn CST WITH (NOLOCK) ON  CST.SurveyResponseID = SR.SurveyResponseID
				LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH (NOLOCK) ON  CST.CandidateSurveyTxnID = CSCMT.CandidateSurveyTxnID
						--LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON  CRW.SurveyQuestionID=SQA.SurveyQuestionID
						WHERE SR.Surveymasterid = @SurveyMasterID )
		
					FROM SurveyResponse SR WITH (NOLOCK)
					LEFT JOIN SurveyResponseTxn SRT WITH (NOLOCK) ON SRT.SurveyResponseId = SR.SurveyResponseId
					LEFT JOIN SurveyMaster SM WITH (NOLOCK) ON SM.SurveyMasterId = SR.SurveyMasterID
					LEFT JOIN SurveyQuestionMaster SQM ON SQM.SurveyQuestionMasterID = SRT.SurveyQuestionMasterID
					--LEFT JOIN SurveyQuestionAction SQA WITH (NOLOCK) ON  CRW.SurveyQuestionID = SQA.SurveyQuestionID
					LEFT JOIN CandidateSurveyTxn CST WITH (NOLOCK) ON  CST.SurveyResponseID = SR.SurveyResponseID
				LEFT JOIN CandidateSurveyCaseMasterTxn CSCMT WITH (NOLOCK) ON  CST.CandidateSurveyTxnID = CSCMT.CandidateSurveyTxnID
					LEFT JOIN vw_CandidateBasicDetail CC WITH (NOLOCK) ON CC.CandidateID = SR.MemberID
					LEFT JOIN RCCaseMaster RCM WITH (NOLOCK) ON  RCM.CaseMasterID = CSCMT.CaseMasterID
					LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID = RCM.RCTeamMemberID
					WHERE SR.SurveyMasterID = @SurveyMasterID --AND  SQA.ActionID=@ActionID  AND CRW.CompanyID = @CompanyID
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
					AND CSCMt.CaseMasterID IS NOT NULL
					GROup BY SR.MemberId,SR.StartDateUtc,CSCMT.CaseMasterID,RCM.RCTeamMemberID,UM.DisplayUserName,FirstName,Lastname,CC.Email,CC.CandidateID
						ORDER BY CAST(SR.StartDateUtc as DATE) DESC

		
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

