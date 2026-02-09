

CREATE PROCEDURE [Beta_usp_IU_RequirementVMSManager] 
--==========================================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
--	Description	:	Insert / Update RequirementVMSManager 
/*
 	Parameters	:	EXEC	 [dbo].Usp_IU_RequirementVMSManager
							@RequirementID  = 115225 ,
							@ClientContactTxnIDs =  NULL 
*/
--==========================================================
@RequirementID INT = 0,
@ClientContactTxnID int = 0
,@CompanyID TINYINT=NULL
,@IsSendRegularUpdatesToVms BIT=NULL
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON
 
	IF @ClientContactTxnID <> 0 and @RequirementID <> 0 
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM RequirementVMSManager  WITH (NOLOCK) WHERE RequirementID = @RequirementID)
 				BEGIN
					INSERT INTO  RequirementVMSManager(ClientContactTxnID,RequirementID,CompanyID,IsSendRegularUpdatesToVms )
						VALUES(@ClientContactTxnID,@RequirementID,@CompanyID,@IsSendRegularUpdatesToVms)
				END
			ELSE
				BEGIN
					UPDATE RequirementVMSManager  SET ClientContactTxnID = @ClientContactTxnID,CompanyID=@CompanyID,IsSendRegularUpdatesToVms=@IsSendRegularUpdatesToVms
						WHERE RequirementID = @RequirementID  
				END  
		END
	ELSE
		BEGIN     
		  DELETE FROM RequirementVMSManager WHERE RequirementID = @RequirementID  
		END     
	 
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

