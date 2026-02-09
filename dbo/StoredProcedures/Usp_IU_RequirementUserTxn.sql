CREATE PROCEDURE [Usp_IU_RequirementUserTxn]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 01-01-2016
-- Description	: Insert/update RequirementUserTxn
-- Parameters	: Exec [Usp_IU_RequirementUserTxn]  0,null,null,null,null,0,0
-- =============================================
 @RequirementID int = 0 
,@RequirementManager int = null
,@TeamLead int =null
,@ResourceCoordinator int  =null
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
				   ( RequirementManager, TeamLead, ResourceCoordinator, AccountManager, IsTLApproved, IsRCApproved, RequirementID )
				VALUES
				   (@RequirementManager, @TeamLead, @ResourceCoordinator, @AccountManager, @IsTLApproved, @IsRCApproved, @RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementUserTxn  SET RequirementManager = @RequirementManager, TeamLead = @TeamLead, 
					ResourceCoordinator = @ResourceCoordinator, AccountManager = @AccountManager, 
						IsTLApproved = @IsTLApproved, IsRCApproved = @IsRCApproved
				    WHERE RequirementID = @RequirementID  
		END
	 
	     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

