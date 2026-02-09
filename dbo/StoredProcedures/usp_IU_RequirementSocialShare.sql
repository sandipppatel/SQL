


CREATE PROCEDURE [usp_IU_RequirementSocialShare]
--================================================
--	Author		: SANDIP PATEL	 
--	Created On	: 27/3/2017
--	Description	: [Usp_IU_RequirementSocialShare]
--	Parameters	: EXEC Usp_IU_RequirementSocialShare 			
--================================================
	@RequirementSocialShareID int = 0
	,@RequirementID int= 0
	,@CandidateID int = NULL
	,@IsRegister bit =  0
	,@ShareWith varchar(20) = NULL
	,@TypeOfCampaign varchar(20) = NULL
	,@ShareDate datetime = NULL 
AS
BEGIN
	BEGIN TRY
		---SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
		SET NOCOUNT ON
		DECLARE @ID INT
		
		IF (@RequirementID  IS NOT NULL and @RequirementID <> '')
				BEGIN
					IF Not EXISTS (SELECT 1 FROM RequirementSocialShare WITH(NOLOCK) WHERE RequirementSocialShareID = @RequirementSocialShareID)
						BEGIN
							 INSERT INTO [dbo].[RequirementSocialShare]
									  ([RequirementID]
									  ,[CandidateID]
									  ,[IsRegister]
									  ,[ShareWith]
									  ,[TypeOfCampaign]
									  ,[ShareDate])
								 VALUES
									  (@RequirementID
									  ,@CandidateID
									  ,@IsRegister
									  ,@ShareWith
									  ,@TypeOfCampaign
									  ,@ShareDate)


							SET @ID=IDENT_CURRENT('RequirementSocialShare')	
							SET  @RequirementSocialShareID=@ID 					
						END	
					ELSE
						BEGIN				
							UPDATE [dbo].RequirementSocialShare SET	
								 [RequirementID]	=   @RequirementID
								,CandidateID		=   @CandidateID
								,IsRegister		=   @IsRegister
								,ShareWith		=   @ShareWith
								,TypeOfCampaign	=   @TypeOfCampaign
								,ShareDate		=   @ShareDate
								WHERE RequirementSocialShareID=@RequirementSocialShareID

							SET @ID = @RequirementSocialShareID
						END
					
				END

		
	SELECT @ID;					
		
SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
		SELECT 0;
	END CATCH;
END

GO

