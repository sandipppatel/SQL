CREATE PROCEDURE [Beta_usp_IU_RangamCaresSurvey_Flag] 
/*
Author		:	SwetaRana
Created ON.	:	18/9/2019
Description :	RangamCares flag Details
Parameter	:	exec [Beta_usp_IU_RangamCaresSurvey_Flag]  @CandidateID = 0,@RepliedDate='',@IsApprovedFlag=1,@IsDisplayOnTestimonial=1
				
				
*/
(
@CandidateID INT = 0,
@RepliedDate DATETIME=NULL,
@IsApprovedFlag BIT= 0,
@IsDisplayOnTestimonial BIT=0,
@CompanyID TINYINT=1,
@CaseMasterID INT=0
)
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON 
	   DECLARE @CandiateRepliedWithID INT=0
	   DECLARE @SurveyQuestionID INT=28 --ChangeAccording to server
		IF(@CandidateID<>0)
			BEGIN
			  
				IF EXISTS(SELECT 1 FROM CandidateRepliedWith WITH(NOLOCK) WHERE CandidateID=@CandidateID AND  CAST(RepliedDate AS DATE)=CAST(@RepliedDate as DATE))
				BEGIN
					UPDATE CandidateRepliedWith SET IsSurveyApproved=@IsApprovedFlag ,IsDisplayOnTestimonial=@IsDisplayOnTestimonial
					WHERE CandidateID=@CandidateID AND  CAST(RepliedDate AS DATE)=CAST(@RepliedDate as DATE) AND CompanyID=CompanyID
					AND CaseMasterID=@CaseMasterID

					--zSET @CandiateRepliedWithID=IDENT_CURRENT('CandidateRepliedWith')

					SET @CandiateRepliedWithID = 
					(SELECT CandidateRepliedWithID FROM CandidateRepliedWith WITH(NOLOCK)
					 WHERE CandidateID=@CandidateID AND  CAST(RepliedDate AS DATE)=CAST(@RepliedDate as DATE)
					 AND SurveyQuestionID=@SurveyQuestionID
					 AND CaseMasterID=@CaseMasterID
					 AND CompanyID=@CompanyID)

					 IF(@CandiateRepliedWithID >0)
					 BEGIN 
					 PRINT @CandiateRepliedWithID
					   EXEC Beta_Usp_IU_Media_TestimonialsSurveyTxn @CandiateRepliedWithID,@CompanyID,0,@IsDisplayOnTestimonial
					 END
					 
				END

			END

    SELECT 1 AS SUCCESS

	SET NOCOUNT OFF
  END TRY
 BEGIN CATCH
    EXEC uspErrorHandling
	SELECT 0 AS SUCCESS
  END CATCH;
END

GO

