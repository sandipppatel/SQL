-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [USP_AI_Get_OnetSurveyMemberAnswer]
	@MemberID as int=192
AS
BEGIN
	
	select SurveyQuestionMasterId,OtherResponse
	from SurveyResponseTxn where SurveyResponseId=(select SurveyResponseId from SurveyResponse where MemberId=@MemberID and SurveyMemberTypeID=2)
	order by SurveyQuestionMasterId
END

GO

