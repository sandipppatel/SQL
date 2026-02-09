
CREATE PROCEDURE[Usp_SC_IU_ClientAccountTxn]
-- =============================================
-- Author		: Haresh Kyada		
-- Create date	: 20 OCT 2022
-- Description	: Insert/update client account status
-- =============================================
@ClientID INT=0,
@EmployerStatusID INT=0,
@Reason VARCHAR(500)=NULL,
@CreatedOrModifiedBy INT=0

AS
    BEGIN         
		BEGIN TRY
	    SET NOCOUNT ON;
        
		DECLARE @ID INT=0

		DECLARE @ClientAccountTxnID INT=0
		SELECT TOP 1 @ClientAccountTxnID=ClientAccountTxnID
		FROM ClientAccountTxn WITH (NOLOCK) 
		WHERE ClientID = @ClientID
		ORDER BY CreatedDate DESC		
		
		IF(@EmployerStatusID IN (2,3))
			BEGIN
				UPDATE ClientMaster SET IsActive=0 WHERE ClientID=@ClientID
			END	
		ELSE
			BEGIN
				UPDATE ClientMaster SET IsActive=1 WHERE ClientID=@ClientID
			END
        
		IF(@EmployerStatusID>0 AND @ClientID>0)
			BEGIN
				INSERT INTO ClientAccountTxn(EmployerStatusID,ClientID,Reason,CreatedBy,CreatedDate)
				VALUES(@EmployerStatusID,@ClientID,@Reason,@CreatedOrModifiedBy,GETDATE()); 
				
				SET @ID  = IDENT_CURRENT('ClientAccountTxn');
			END
		SELECT @ID 
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling
	END CATCH
END;

GO

