CREATE PROCEDURE [Usp_AI_IU_RequirementExperience]
	-- =============================================
	-- Author       : Sunil Jadhav.
	-- Create date	: 10 June 2022
	-- Description	: Requirement Experienceto be stored in Table.
	-- Parameters	: Exec [dbo].[Usp_AI_IU_RequirementExperience]
	-- =============================================
	@RequirementID     INT           = 0,
	@MinimumExperience VARCHAR (255) = 0,
	@MaximumExperience VARCHAR (255) = 0,
	@Text              VARCHAR (MAX) = NULL,
	@UserID            INT           = 0 ,
	@Result            VARCHAR (MAX) = NULL    
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
 
    --select 'step 1 '
	IF EXISTS (SELECT 1 FROM RequirementMaster WITH (NOLOCK) WHERE RequirementID = @RequirementID )
	BEGIN
		--select 'step 2 ' 
		IF NOT EXISTS (SELECT 1 FROM RequirementExperience WITH (NOLOCK) WHERE RequirementID = @RequirementID)
			BEGIN
				INSERT INTO RequirementExperience(
												  RequirementID  ,   
												  MinimumExperience ,
												  MaximumExperience, 
												  [Text],            
												  UserID,
												  ModifiedBy,            
												  FlagID ,
												  Result,
												  CreatedDate,
												  ModifiedDate            
												 )
							   VALUES (
									  @RequirementID ,   
									  @MinimumExperience,
									  @MaximumExperience,
									  @Text ,            
									  @UserID ,
									  @UserID,
									  0,
									  @Result,
									  GETDATE(),
									  GETDATE()        
									  )
				END
				 ELSE 
				    IF EXISTS (SELECT 1 FROM RequirementEducation WITH (NOLOCK) WHERE RequirementID = @RequirementID)
				     BEGIN 
				   
				          UPDATE [dbo].[RequirementExperience]
					      SET 
								  
								MinimumExperience = @MinimumExperience ,
								MaximumExperience = @MaximumExperience, 
								[Text] = @Text, 
								ModifiedBy = @UserID,            
								FlagID = 1 ,
								Result = @Result,								
								ModifiedDate = GETDATE()
								WHERE RequirementID = @RequirementID

				     END 
		         
              END
	
	SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

