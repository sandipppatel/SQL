CREATE PROCEDURE [Beta_usp_IU_ExitInterview_V2]
-- =============================================
--Author        :    Ravisha joshi
--Created ON.    :   18 Jan 2024
--Parameter        : EXEC [Beta_usp_IU_ExitInterview] 1
--Description	: Insert or update survey from candidate replied  individual 
--==============================================

@CandidateID INT = 0,
@SurveyMasterID INT = NULL,
@SurveyMemberTypeID INT = NULL,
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

            DECLARE @SurveyQuestionMasterID INT = 0,
                    @RepliedWithOtherText [varchar](1000)= NULL,
	        	    @UserID  INT = 0,
					@SurveyAnswerMasterID INT = 0,
					@ISSurveyType [int] = 0,  
					@SurveyResponseId INT = 0

	        DECLARE @count INT = 0,
	        	    @Counter INT = 0
          		  SET @count = (select count(*) from  #CandExitInterviewReply)
				  SET @Counter = 1

	IF Not exists (SELECT 1 from SurveyResponse sr WITH (NOLOCK) 
						INNER JOIN SurveyResponseTxn srt WITH(NOLOCK) ON sr.SurveyResponseId = srt.SurveyResponseId
						 where MemberId = @CandidateID AND [SurveyQuestionMasterId] = @SurveyQuestionMasterID) 
       BEGIN 
			INSERT INTO [dbo].[SurveyResponse]
				( MemberID
				, SurveyMemberTypeID
				, SurveyMasterID
				, StartDateUtc
				, EndDateUtc
				, EventMasterId
				)
			VALUES(
				@CandidateID,
				@SurveyMemberTypeID,
				@SurveyMasterID,
				GETDATE(),
				GETDATE(),
				NULL
				)

			SET @SurveyResponseId = IDENT_CURRENT('SurveyResponse');

			IF EXISTS (SELECT 1 FROM SurveyMemberType WITH (NOLOCK) WHERE  SurveyMemberTypeName = 'Candidate' and SurveyMemberTypeID = @SurveyMemberTypeID )
			BEGIN
				INSERT INTO [dbo].[CandidateSurveyTxn]
					   ([CandidateID]
					   ,[SurveyResponseId]
					   ,[EAI]
					   ,[ScoreDate])
				 VALUES
					   (@CandidateID
					   ,@SurveyResponseId
					   ,NULL
					   ,NULL)

				DECLARE @CandidateSurveyTxnID INT = IDENT_CURRENT('CandidateSurveyTxn');

				INSERT INTO [dbo].[CandidateSurveyCaseMasterTxn]
						   ([CandidateSurveyTxnID]
						   ,[UserID]
						   ,[CaseMasterID]
						   ,[ISSurveyType])
					 SELECT TOP 1
						   @CandidateSurveyTxnID
						   ,UserID
						   ,NULL
						   ,ISSurveyType
					 FROM @CandidateRepliedWith
				END
			END
	ELSE
	BEGIN
		select @SurveyResponseId = SurveyResponseId from SurveyResponse WITH (NOLOCK) where MemberId = @CandidateId and SurveyMasterID = @SurveyMasterID
		SET @CandidateSurveyTxnID  = (SELECT top 1 CandidateSurveyTxnID  FROM CandidateSurveyTxn WITH (NOLOCK) WHERE SurveyResponseID = @SurveyResponseId);

		 IF EXists(SELECT 1 FROM CandidateSurveyCaseMasterTxn WITH (NOLOCK) WHERE CandidateSurveyTxnID =  @CandidateSurveyTxnID)
		 BEGIN
				UPDATE CandidateSurveyCaseMasterTxn 
	              SET [UserID]                =@UserID,
		        	  [ISSurveyType]           = @ISSurveyType
		         WHERE CandidateSurveyTxnID = @CandidateSurveyTxnID
		END
		ELSE
		BEGIN
			INSERT INTO [dbo].[CandidateSurveyCaseMasterTxn]
						   ([CandidateSurveyTxnID]
						   ,[UserID]
						   ,[CaseMasterID]
						   ,[ISSurveyType])
					 SELECT TOP 1
						   @CandidateSurveyTxnID
						   ,UserID
						   ,NULL
						   ,ISSurveyType
					 FROM @CandidateRepliedWith
		END
				 
	END

	WHILE ( @Counter <= @count )
	 BEGIN                    
			 SELECT @SurveyQuestionMasterID      =[SurveyQuestionID],
			        @RepliedWithOtherText  = [RepliedWithOtherText],
					@UserID                = [UserID],
					@SurveyAnswerMasterID = [SurveyOfferedAnswerID],
					@ISSurveyType          =  [ISSurveyType]
				FROM #CandExitInterviewReply
				WHERE ID = @Counter

		IF Not exists (SELECT 1 from SurveyResponseTxn WITH(NOLOCK) 
				where SurveyResponseId = @SurveyResponseId AND [SurveyQuestionMasterId] = @SurveyQuestionMasterID) 
       BEGIN 				
			
				INSERT INTO [dbo].[SurveyResponseTxn]
				   ([SurveyResponseId]
				   ,[SurveyQuestionMasterId]
				   ,[SurveyAnswerMasterId]
				   ,[OtherResponse])			 
				 VALUES
					(@SurveyResponseId
				   ,@SurveyQuestionMasterId
				   ,@SurveyAnswerMasterID
				   ,@RepliedWithOtherText)
				
			
				
			END
     ELSE IF  exists (SELECT 1 from SurveyResponse sr WITH (NOLOCK) 
						INNER JOIN SurveyResponseTxn srt WITH(NOLOCK) ON sr.SurveyResponseId = srt.SurveyResponseId
						 where MemberId = @CandidateID AND [SurveyQuestionMasterId] = @SurveyQuestionMasterID)
              BEGIN
				SET @SurveyResponseId = (SELECT sr.SurveyResponseID from SurveyResponse sr WITH (NOLOCK) 
						INNER JOIN SurveyResponseTxn srt WITH(NOLOCK) ON sr.SurveyResponseId = srt.SurveyResponseId
						 where MemberId = @CandidateID AND [SurveyQuestionMasterId] = @SurveyQuestionMasterID);
				
				UPDATE [dbo].[SurveyResponseTxn]
				   SET [SurveyQuestionMasterId] = @SurveyQuestionMasterId
					  ,[SurveyAnswerMasterId] = @SurveyAnswerMasterId
					  ,[OtherResponse] = @RepliedWithOtherText
				 WHERE [SurveyResponseId] = @SurveyResponseId	
	           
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

