CREATE PROCEDURE [Beta_Usp_IU_RequirementSkillsAI] 
-- =============================================
-- Author:		Kruti Tur
-- Create date: 21-06-2022
-- Description:	<Description,,>
-- =============================================
--DECLARE 
	@RequirementId int = 0,  ---51398,
	@SkillIDStr varchar(255) = '', ---'186859,187520,187974,188245,189333',
	@UserID int = 0,
	@FlagId int = 0
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @RequirementSkillsID INT  = 0 

	select @RequirementSkillsID = RequirementSkillsID from RequirementSkills WITH(NOLOCK) where RequirementID = @RequirementId
    -- Insert statements for procedure here
	IF((select count(1) from RequirementSkills WITH(NOLOCK) where RequirementID = @RequirementId) = 0)
	BEGIN 
			INSERT INTO dbo.RequirementSkills
				   (RequirementID,SkillParsedID,SkillsAddedID,UserID,FlagID,ISActive,CreatedDate)
			 VALUES
				   (@RequirementID,null,@SkillIDStr,@UserID,@FlagID,1,GETDATE())
	END
	ELSE 
	BEGIN
		update RequirementSkills
				  set SkillsAddedID = @SkillIDStr,
						FlagID = @FlagID, 
						ModifiedDate = GETDATE(),
						ModifiedBy = @UserID 
					where RequirementID = @RequirementId and ISActive=1

	END					
 

	IF @SkillIDStr IS NOT NULL 
	BEGIN
		--Select @SkillIDStr
		SET @SkillIDStr = REPLACE (REPLACE(@SkillIDStr,'[',''),']','')
		Exec [USP_AI_IU_SkillsAddedTxn]   
				 @RequirementID  = @RequirementID ,
				 @SkillsAddedID  = @SkillIDStr,
				 @RequirementSkillsID	= @RequirementSkillsID,
				 @UserId	 = @UserID; 

	END


END

GO

