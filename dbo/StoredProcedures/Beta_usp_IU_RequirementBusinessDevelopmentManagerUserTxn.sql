

-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert/update Business Development Manager
-- Parameters	: Exec [usp_IU_RequirementBusinessDevelopmentManagerUserTxn]  2, 28319
-- =============================================
CREATE PROCEDURE [Beta_usp_IU_RequirementBusinessDevelopmentManagerUserTxn]
	@RequirementID int = 0 
	,@BDMUserID int=0
	,@CompanyID TINYINT=NULL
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
							(RequirementID,BDMUserID,CompanyID )
						VALUES(@RequirementID,@BDMUserID,@CompanyID )
				END
			ELSE
				BEGIN
					UPDATE RequirementBusinessDevelopmentManagerUserTxn  SET BDMUserID= @BDMUserID
						,CompanyID=@CompanyID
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

