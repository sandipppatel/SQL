
CREATE PROCEDURE [Beta_usp_IU_ExitInterview]
-- =============================================
        --Author        :    Kruti Tur
        --Created ON.    :   02-Nov-2023
        --Parameter        : EXEC [Beta_usp_IU_ExitInterview] 1
		--Description	: Insert or update survey from candidate replied  individual 
--==============================================
--Change History
--Sr,No         Name               Date              CAB ID/Reason                       Changes 
-- 1)         Sunil Jadhav       09 Nov 2023         Dot Net team request          Added loop to update & Insert 
-- =============================================
@CandidateID INT = 0,
@CandidateRepliedWith CandidateRepliedWithType READONLY
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF  EXISTS (SELECT 1 FROM @CandidateRepliedWith)
			BEGIN
					  IF OBJECT_ID(N'tempdb..#CandExitInterviewReply') IS NOT NULL
						  DROP TABLE #CandExitInterviewReply

			  CREATE TABLE #CandExitInterviewReply(
			                       [ID] [INT] IDENTITY (1,1) ,
	                               [CandidateID] [int] NOT NULL,
	                               [SurveyQuestionID] [int] NOT NULL,
	                               [SurveyOfferedAnswerID] [int] NULL,
	                               [RepliedWithOtherText] [varchar](1000) NULL,
	                               [UserID] [int] NOT NULL,
	                               [ISSurveyType] [int] NOT NULL   
											 )

                 INSERT INTO #CandExitInterviewReply
                     SELECT * from @CandidateRepliedWith
 
            DECLARE @SurveyQuestionID INT =0,
                    @RepliedWithOtherText [varchar](1000)=NULL,
	        	    @UserID  INT =0,
					@SurveyOfferedAnswerID INT =0,
					@ISSurveyType [int] =0  

	        DECLARE @count INT =0,
	        	    @Counter INT =0
          		  SET @count= (select count(*) from  #CandExitInterviewReply)
				  SET @Counter=1

	WHILE ( @Counter <=@count )
	 BEGIN                    
			 SELECT @SurveyQuestionID      =[SurveyQuestionID],
			        @RepliedWithOtherText  = [RepliedWithOtherText],
					@UserID                = [UserID],
					@SurveyOfferedAnswerID =[SurveyOfferedAnswerID],
					@ISSurveyType          =  [ISSurveyType]
				FROM #CandExitInterviewReply
				WHERE ID=@Counter

IF Not exists (SELECT 1 from [CandidateRepliedWith] WITH (NOLOCK) where CandidateID =@CandidateID AND [SurveyQuestionID]= @SurveyQuestionID) 
       BEGIN 
				INSERT INTO [dbo].[CandidateRepliedWith]
					( [CandidateID]
					, [SurveyQuestionID]
					,[SurveyOfferedAnswerID]
					, [RepliedWithOtherText]
					, [UserID]
					, [RepliedDate]
					,[ISSurveyType]
					)
				VALUES(
					@CandidateID,
					@SurveyQuestionID,
					@SurveyOfferedAnswerID,
					@RepliedWithOtherText,
					@UserID,
					GETDATE(),
					@ISSurveyType
					)				
			END
     ELSE IF  exists (SELECT 1 from [CandidateRepliedWith] WITH (NOLOCK) where CandidateID =@CandidateID AND [SurveyQuestionID]= @SurveyQuestionID)
              BEGIN
	            UPDATE [CandidateRepliedWith] 
	              SET [RepliedWithOtherText]  =@RepliedWithOtherText,
				      [SurveyOfferedAnswerID] =@SurveyOfferedAnswerID,
		              [UserID]                =@UserID,
		        	  [RepliedDate]           = GETDATE()
		        	 WHERE CandidateID = @CandidateID  AND SurveyQuestionID = @SurveyQuestionID 
	          END 
			SET @Counter=@Counter+1   
		 END
END			
      Select top 1 ISNULL(NULLIF(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''),ISNULL(Email,'cm'))AS CandidateName	From CandidateMaster CM WITH(NOLOCK)
			Inner Join @CandidateRepliedWith CRW ON CRW.CandidateID = CM.CandidateID

	END TRY
	BEGIN CATCH
			EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

