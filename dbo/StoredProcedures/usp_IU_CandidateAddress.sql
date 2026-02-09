
CREATE PROCEDURE [usp_IU_CandidateAddress]
-- =============================================
-- Author		: nikita
-- Create date	: 01-12-2015
-- Description	: Insert CandidateAddress 
-- Parameters	: Exec [usp_IU_CandidateAddress] 
-- =============================================
-- Add the parameters for the stored procedure here		
	   @Address1 VARCHAR(200)=NULL
	  ,@Address2  VARCHAR(200)=NULL
	  ,@ZIPCode NVARCHAR(15)=NULL
	  ,@ZIPCodeID INT = 0 
	  ,@AddressID int =0	  
	  ,@CandidateID int =0	 
AS
BEGIN
	BEGIN TRY
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	declare @ID int=0
	
	 --add/update addressmaster
	 Exec dbo.usp_IU_AddressMaster 
								 @Address1
								,@Address2
								,@ZIPCode
								,@ZIPCodeID
								,@AddressID
								,@ID output
	--add [CandidateContactTxn] for new address
	if(@ID<>0 
		AND NOT EXISTS (SELECT 1 FROM CandidateContactTxn WHERE CandidateID=@CandidateID))
	begin
	   INSERT INTO [dbo].[CandidateContactTxn]
          ( 
              [AddressID]
			 ,[CandidateID]
          )  
     VALUES 
          (            
		     @ID
		    ,@CandidateID
          ) 
	end


	
	SELECT  @ID 
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

