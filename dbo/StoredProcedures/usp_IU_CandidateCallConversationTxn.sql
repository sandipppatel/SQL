
CREATE PROCEDURE [usp_IU_CandidateCallConversationTxn]
-- =============================================
-- Author		: Nikita
-- Create date	: 11-1-2016
-- Description	: Insert/update CandidateCallConversationTxn 
-- Parameters	:	
/*
EXEC	 [dbo].[usp_IU_CandidateCallConversationTxn]
		  @CandidateCallConversationTxnID=41
		,@CallConversationID =138556
		,@RequirementID =5618
		,@UserID =118
		,@ContactNumber=N'9736480451'
		,@CandidateID=210473
		,@CallConversationText=N'Subject for Call : rq Was Call Connected & Candidate Greeted Properly? Response : No <#Call Summary#>'
		,@CallSummary =null
		,@TemplateID =18
*/
-- =============================================
-- Add the parameters for the stored procedure here		
	     @CandidateCallConversationTxnID int=0
		,@CallConversationID int=0
		,@RequirementID int=0
		,@UserID int=0
		,@ContactNumber varchar(20)=null
		,@CandidateID int=0
		,@CallConversationText varchar(max)=null
		,@CallSummary varchar(500)=null
		,@TemplateID int=0
		,@OtherPhoneNumber varchar(15)=null
	


AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	declare @ID int=0
	 
	 --I/U FOR CallConversation 
	 if(@TemplateID<>0)
		begin
			IF EXISTS (SELECT 1 FROM TemplateMaster WITH(NOLOCK) WHERE TemplateID=@TemplateID)--CHECK FOR FK
				begin
					if(@CallConversationID=0 
					OR NOT EXISTS (SELECT 1 FROM CallConversation WITH(NOLOCK) WHERE CallConversationID=@CallConversationID))
						BEGIN
							INSERT INTO [dbo].[CallConversation]
								 (
								 	CallConversationText
								 	,CallSummary
								 	,TemplateID
								 )  
								VALUES
								 (
									 @CallConversationText
									,RTRIM(LTRIM(@CallSummary))
									,@TemplateID
								 ) 
							Set  @CallConversationID=IDENT_CURRENT('CallConversation')
						END
					ELSE 
						BEGIN
							UPDATE  [dbo].[CallConversation]
										SET								
											 CallConversationText=@CallConversationText
								 			,CallSummary=RTRIM(LTRIM(@CallSummary))
								 			,TemplateID	=@TemplateID
								  WHERE CallConversationID=@CallConversationID
							SET @ID=@CallConversationID 
						END
				END
		END

	 --I/U FOR CandidateCallConversationTxn
	 IF (@CallConversationID<>0
		AND	(@CandidateID<>0 and EXISTS (SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID=@CandidateID))--CHECK FOR FK
		AND (@RequirementID<>0 AND EXISTS (SELECT 1 FROM RequirementMaster WITH(NOLOCK) WHERE RequirementID=@RequirementID))--CHECK FOR FK
		)
			BEGIN
				IF(NOT EXISTS (SELECT 1 FROM CandidateCallConversationTxn WITH(NOLOCK) WHERE CallConversationID=@CallConversationID))
					BEGIN
						INSERT INTO [dbo].[CandidateCallConversationTxn]
							(								
								 CallConversationID
								,CandidateID
								,RequirementID
								,UserID
								,CandidateCallConversationDate
								,ContactNumber
							)
							VALUES
							(
								 @CallConversationID
								,@CandidateID
								,@RequirementID
								,@UserID
								,GETDATE()
								,@ContactNumber
							)
						SET @ID=IDENT_CURRENT('CandidateCallConversationTxn')
					END
				ELSE
					BEGIN
						UPDATE  [dbo].[CandidateCallConversationTxn]
								SET								
									 --CallConversationID=@CallConversationID            
									CandidateID=@CandidateID
									,RequirementID=@RequirementID
									,UserID=@UserID
									--,CandidateCallConversationDate =GETDATE()
									,ContactNumber=@ContactNumber
						 WHERE CallConversationID=@CallConversationID
						SET @ID=@CandidateCallConversationTxnID						
					END
			END
	
	
	--I/U other Phone number-CandidateMaster
	IF(@OtherPhoneNumber<>'' AND @OtherPhoneNumber IS NOT NULL)
	BEGIN
		Declare @Mobile varchar(20)=null
		Declare @Home varchar(20)=null
		Declare @Work varchar(20)=null


		select @Mobile=Mobile
			,@Home=Home
			,@Work=Work
			From CandidateMaster WHERE CandidateID=@CandidateID

		IF @Mobile IS NULL OR @Mobile=''
			BEGIN
				UPDATE CandidateMaster SET Mobile=REPLACE(@OtherPhoneNumber,'-','') 
					WHERE CandidateID=@CandidateID
			END
		ELSE IF @HOME IS NULL OR @Home=''
			BEGIN
				UPDATE CandidateMaster SET Home=REPLACE(@OtherPhoneNumber,'-','') 
					WHERE CandidateID=@CandidateID
			END
		ELSE IF @Work IS NULL OR @Work=''
			BEGIN
				UPDATE CandidateMaster SET Work=REPLACE(@OtherPhoneNumber,'-','') 
					WHERE CandidateID=@CandidateID
			END
	END
	
	
	
	Select @ID
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

