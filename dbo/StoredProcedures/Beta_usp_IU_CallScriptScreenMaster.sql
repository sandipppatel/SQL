


-- =============================================
-- Author:		nikita
-- Create date: 07-1-2016
-- Description: Insert/update/delete CallScriptScreenMaster 
-- 	Parameters	:	
/*
EXEC	 [dbo].[usp_IU_CallScriptScreenMaster]
		@CallScriptScreenID =21
		,@CallScriptID =1
		,@CallScriptScreenTitle =N'Reason To Call'
		,@CallScriptScreenDescription =N'This is to find out if the Candidate is called for the first time for this Requirement for Discussion?'
		,@CallScriptScreenContent =N'<div class="conversation">  <div class="infoBox"><span class="infoIcon"></span>  <p>Please Click On <span style="color: #ff0000;">YES</span> Button if the Candidate is being Called for this Requirement for the First Time for Discussion<br /> <span style="color: #ff0000;">OR</span><br /> If You have already Discussed this Requirement and you are calling for Follow UP then Click On <span style="color: #ff0000;">NO</span> Button</p>  </div>  </div>'
		,@CallScriptScreenConversationText=N'Are you Calling this Candidate to discuss this Requirement for the First Time?'
		,@IsStartUpScreen =0
		,@AgreeScreenSequence=22
		,@DisagreeScreenSequence=31
*/
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_CallScriptScreenMaster]
	-- Add the parameters for the stored procedure here		
	     @CallScriptScreenID int=0
		,@CallScriptID int=0
		,@CallScriptScreenTitle varchar(100)=null
		,@CallScriptScreenDescription varchar(500)=null
		,@CallScriptScreenContent varchar(max)=null
		,@CallScriptScreenConversationText varchar(500)=null
		,@IsStartUpScreen bit=0
		--CallScriptScreenSequence
		,@AgreeScreenSequence int=null
		,@DisagreeScreenSequence int=null
		,@CompanyID TINYINT=NULL

AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	declare @ID int=0,
	@CallScriptScreenSequenceID int=0
	--insert /update CallScriptScreenMaster
	if(@CallScriptScreenTitle is not null 
		and @CallScriptID<>0
		and Exists (select 1 from CallScriptMaster with (nolock) where CallScriptID= @CallScriptID)
	  )
		begin
			--add [CallScriptScreenMaster] for new reference
			if (@CallScriptScreenID=0 OR Not Exists (select 1 from CallScriptScreenMaster with (nolock) where CallScriptScreenID= @CallScriptScreenID))
				begin		
					INSERT INTO [dbo].[CallScriptScreenMaster]
						( 
							 CallScriptID
							,CallScriptScreenTitle
							,CallScriptScreenDescription
							,CallScriptScreenContent
							,CallScriptScreenConversationText
							,IsStartUpScreen
							,CompanyID
						)  
					VALUES 
						(            
							 @CallScriptID
							,RTRIM(LTRIM(@CallScriptScreenTitle))
							,RTRIM(LTRIM(@CallScriptScreenDescription))
							,@CallScriptScreenContent
							,RTRIM(LTRIM(@CallScriptScreenConversationText))
							,@IsStartUpScreen
							,@CompanyID
						) 
					Set  @ID=IDENT_CURRENT('CallScriptScreenMaster')					
			end
			else
				begin
				 --update [CallScriptScreenMaster] 
					UPDATE [dbo].[CallScriptScreenMaster] SET 
									  CallScriptID=@CallScriptID
									  ,CallScriptScreenTitle=RTRIM(LTRIM(@CallScriptScreenTitle))
									  ,CallScriptScreenDescription=RTRIM(LTRIM(@CallScriptScreenDescription))
									  ,CallScriptScreenContent=@CallScriptScreenContent
									  ,CallScriptScreenConversationText=RTRIM(LTRIM(@CallScriptScreenConversationText))
									  ,IsStartUpScreen=@IsStartUpScreen
									  ,CompanyID=@CompanyID
								where CallScriptScreenID= @CallScriptScreenID
					Set  @ID=@CallScriptScreenID
				end

			--insert/update for CallScriptScreenSequence
			if(@ID<>0)
				begin				
					if NOT EXISTS(select 1 from CallScriptScreenSequence with (nolock) where CallScriptScreenID= @ID)
						begin
							INSERT INTO [dbo].[CallScriptScreenSequence]
								( 
									AgreeScreenSequence
									,DisagreeScreenSequence
									,CallScriptScreenID
									,CompanyID
								)  
							VALUES 
								(	
									@AgreeScreenSequence	
									,@DisagreeScreenSequence
									,@ID	
									,@CompanyID
								) 					
						end
					ELSE
						begin
							UPDATE [dbo].[CallScriptScreenSequence] SET 
									 AgreeScreenSequence=@AgreeScreenSequence
									,DisagreeScreenSequence=@DisagreeScreenSequence
									,CompanyID=@CompanyID
							where CallScriptScreenID=@ID 
						end
				end
		end
	--delete [CallScriptScreenMaster] and CallScriptScreenSequence
	else if(@CallScriptScreenID<>0)
	begin
		
	   if Exists (select 1 from CallScriptScreenMaster with (nolock) where CallScriptScreenID= @CallScriptScreenID)
			begin	
				--first delete CallScriptScreenSequence
				Delete [dbo].CallScriptScreenSequence  where CallScriptScreenID= @CallScriptScreenID
						
				Delete [dbo].[CallScriptScreenMaster]  where CallScriptScreenID= @CallScriptScreenID
				Set  @ID=@CallScriptScreenID

			end	
	end
	
	
	
	
	Select @ID
	
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

