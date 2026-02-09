CREATE PROCEDURE [Usp_IU_RequirementVMSManager] 
--==========================================================
--	Author		:	Sandip Patel
--	Created date:	04-11-2014
--	Description	:	Insert / Update RequirementVMSManager 
/*
 	Parameters	:	EXEC	 [dbo].Usp_IU_RequirementVMSManager
							@RequirementID  = 115225 ,
							@ClientContactTxnIDs =  NULL 
*/
--==========================================================
@RequirementID INT = 0,
@ClientContactTxnID int = 0
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
 
	IF @ClientContactTxnID <> 0 and @RequirementID <> 0 
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM RequirementVMSManager  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 		BEGIN
			INSERT INTO  RequirementVMSManager 
				   (ClientContactTxnID
				   ,RequirementID)
				VALUES
				   (@ClientContactTxnID
				   ,@RequirementID)
		END
		ELSE
		BEGIN
			UPDATE RequirementVMSManager  SET ClientContactTxnID = @ClientContactTxnID
				   WHERE RequirementID = @RequirementID  
		END  
	END
	ELSE IF @ClientContactTxnID = 0 and @RequirementID <> 0 
	BEGIN     
		  DELETE FROM RequirementVMSManager WHERE RequirementID = @RequirementID  
	END     
	
	 
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

