
CREATE PROCEDURE [Usp_SC_IU_RequirementUserTxn]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 21st Sept 2022
-- Description	: Insert/update RequirementUserTxn
-- Parameters	: Exec [Usp_IU_RequirementUserTxn]  0,null,null,null,null,0,0
-- =============================================
 @RequirementID int = 0 
,@AccountManager int =null
,@IsTLApproved bit =0
,@IsRCApproved bit =0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

		IF NOT EXISTS (SELECT 1 FROM RequirementUserTxn  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementUserTxn 
				   ( AccountManager, IsTLApproved, IsRCApproved, RequirementID )
				VALUES
				   ( @AccountManager, @IsTLApproved, @IsRCApproved, @RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementUserTxn  SET AccountManager = @AccountManager, 
						IsTLApproved = @IsTLApproved, IsRCApproved = @IsRCApproved
				    WHERE RequirementID = @RequirementID  
		END
	 
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

