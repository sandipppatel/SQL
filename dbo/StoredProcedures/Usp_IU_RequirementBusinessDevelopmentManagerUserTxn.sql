

-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 07/16/2017
-- Description	: Insert/update Business Development Manager
-- Parameters	: Exec [usp_IU_RequirementBusinessDevelopmentManagerUserTxn]  2, 28319
-- =============================================
CREATE PROCEDURE [Usp_IU_RequirementBusinessDevelopmentManagerUserTxn]
	@RequirementID int = 0 
	,@BDMUserID int=0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
	IF @BDMUserID <> 0
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM RequirementBusinessDevelopmentManagerUserTxn 
				WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 				BEGIN
					INSERT INTO  RequirementBusinessDevelopmentManagerUserTxn 
							(RequirementID,BDMUserID)
						VALUES(@RequirementID,@BDMUserID)
				END
			ELSE
				BEGIN
					UPDATE RequirementBusinessDevelopmentManagerUserTxn  SET BDMUserID= @BDMUserID
					  WHERE RequirementID = @RequirementID  
				END
		END
	ELSE
		BEGIN
			DELETE FROM RequirementBusinessDevelopmentManagerUserTxn 
				WHERE RequirementID = @RequirementID
		END
	
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

