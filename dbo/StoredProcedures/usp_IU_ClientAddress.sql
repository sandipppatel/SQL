
CREATE PROCEDURE [usp_IU_ClientAddress]
-- =============================================
-- Author:		Nehal
-- Create date: 01-06-2015
-- Description: Insert Client Address 
-- Parameters	:	Exec [usp_IU_ClientAddress] 
-- =============================================
-- Add the parameters for the stored procedure here		
	   @Address1 VARCHAR(200) = NULL
	  ,@Address2 VARCHAR(200) = NULL
	  ,@ZIPCode VARCHAR(15) = NULL
	  ,@ZIPCodeID INT = 0
	  ,@AddressID int = 0	  
	  ,@ClientID int = 0	 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	DECLARE @ID INT
	
	--SELECT
	--		Address1,
	--		Address2,
	--		ZIPCodeID	
	--	 FROM AddressMaster
	--	 WHERE AddressID = @AddressID

	 --add/update addressmaster
	 EXEC dbo.usp_IU_AddressMaster 
								 @Address1
								,@Address2
								,@ZIPCode
								,@ZIPCodeID
								,@AddressID
								,@ID OUTPUT
	--add [CandidateContactTxn] for new address
	IF(@AddressID=0 and @ID<>0)
	BEGIN
	   INSERT INTO [dbo].[ClientAddressTxn]
          ( 
              [AddressID]
			 ,[ClientID]
          )  
     VALUES 
          (            
		     @ID
		    ,@ClientID
          ) 
	END
	
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

