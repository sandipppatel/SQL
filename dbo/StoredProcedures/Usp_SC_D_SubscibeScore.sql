
CREATE PROCEDURE [Usp_SC_D_SubscibeScore]
-- ==========================================================================================
-- Author:		Vishakha Thorave
-- Create date:	10 Jan 2020
-- Description:	Delete subscribe score entries 
-- EXEC command:EXEC Usp_SC_D_SubscibeScore 89

-- ==========================================================================================
-- Add the parameters for the stored procedure here
@SubscribeScoreId     INT           = 0
AS
    BEGIN
         -- SET NOCOUNT ON added to prevent extra result sets from
         -- interfering with SELECT statements.
         SET NOCOUNT ON;		
       Declare @ID int;
         BEGIN TRY				
            --    BEGIN
					 BEGIN TRANSACTION;
					 delete from SubscribeScoreScheduleTxn where SubscribeScoreID =@SubscribeScoreId;
					  select @ID = @@ROWCOUNT
					  if @ID > 0
					  BEGIN
                            DELETE from  
						    SubscribeScore
                            WHERE SubscribeScoreID = @SubscribeScoreId;							
                        END
						 select @@ROWCOUNT
					  COMMIT TRANSACTION;
			   -- END;
  
         END TRY
         BEGIN CATCH
		    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
             EXEC uspErrorHandling;;
         END CATCH;
         SET NOCOUNT OFF;
     END;

GO

