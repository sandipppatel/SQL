
CREATE PROCEDURE[Usp_SC_IU_RequirementCollectionTxn]
  -- =============================================
  -- Author:		Suchit Khunt
  -- Create date: 20-04-2022
  -- Description:	Add / Update Requirement Collection Txn
  -- =============================================
  @RequirementID AS INT = NULL,
  @JobCollectionID AS INT = NULL 
  AS
  BEGIN
   BEGIN TRY		
  		DECLARE @RequirementCollectionTxnID AS INT;
 		IF NOT EXISTS (SELECT 1 FROM RequirementCollectionTxn RCT WITH(NOLOCK) 
  			WHERE RCT.RequirementID = @RequirementID AND RCT.JobCollectionID = @JobCollectionID)
  			BEGIN	
  				BEGIN TRANSACTION;			
  					INSERT INTO [dbo].[RequirementCollectionTxn]
  							   ([RequirementID]
  							   ,[JobCollectionID])
  						 VALUES
  							   (@RequirementID
  							   ,@JobCollectionID)
  					SET @RequirementCollectionTxnID = IDENT_CURRENT('RequirementCollectionTxn');
  				COMMIT TRANSACTION;
  			END;
  		ELSE
  			BEGIN
  				SELECT @RequirementCollectionTxnID = RequirementCollectionTxnID FROM RequirementCollectionTxn RCT WITH(NOLOCK) 
  					WHERE RCT.RequirementID = @RequirementID AND RCT.JobCollectionID = @JobCollectionID;
  			END;
  		SELECT @RequirementCollectionTxnID;
  	END TRY
  	BEGIN CATCH
  	    IF @@TRANCOUNT > 0
  	        ROLLBACK TRANSACTION;
  	    EXEC uspErrorHandling;
  	END CATCH;
  END

GO

