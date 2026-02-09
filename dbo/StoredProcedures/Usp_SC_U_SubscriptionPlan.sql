
CREATE PROCEDURE[Usp_SC_U_SubscriptionPlan]
-- ==========================================================================================
-- Author:		Vishakha Thorave
-- Create date:	31Jan 2022
-- Description:	Update subscription plan after updating inserting the new alert 
-- EXEC command:EXEC Usp_SC_U_SubscriptionPlan 

-- ==========================================================================================
-- Add the parameters for the stored procedure here
@SubscriptionEmployerTxnID     INT   = 0,
@UsedAutomaticIndicator        INT   = 0,
@UsedEmailRegister        INT        = 0,
@UserId  INT                = 0
AS
   BEGIN
      SET NOCOUNT ON;
         BEGIN TRY
             BEGIN
			    BEGIN TRANSACTION;
                      UPDATE SubscriptionEmployerTxn
                          SET
                             UsedAutomaticIndicator = @UsedAutomaticIndicator,
							 UsedEmailRegister =@UsedEmailRegister,                      
                               ModifiedDate = GETDATE(),
							   ModifiedBy =@UserId 
                         WHERE SubscriptionEmployerTxnID = @SubscriptionEmployerTxnID;
						 select @@ROWCOUNT
					 COMMIT TRANSACTION;
		      END;													                                                                                          
         END TRY
         BEGIN CATCH
		  ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

