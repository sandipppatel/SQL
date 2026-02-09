

CREATE PROCEDURE [usp_SC_IU_ClientAtsTxn]
-- =============================================
--Author		: HARESH KYADA
--Created On	: 04 NOV 2022
--Description	: [usp_SC_IU_ClientAtsTxn]
--Parameters	: exec usp_SC_IU_ClientAtsTxn  
-- =============================================
@ClientAtsTxnID INT =0, 
@ClientID INT =0, 
@MappingClientID int= 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		DECLARE @CompanyID INT=1
		
		IF(NOT EXISTS
           (
               SELECT 1
               FROM dbo.ClientAtsTxn WITH(NOLOCK)
               WHERE ClientID = @ClientID
           ))
			BEGIN
				IF(@MappingClientID>0)
					BEGIN
						INSERT INTO [dbo].ClientAtsTxn
							(ClientID
							,MappingClientID
							,CompanyID
							)
						VALUES
							(
								@ClientID
								,@MappingClientID
								,@CompanyID
							)	
							
					END	
			END	
		ELSE
			BEGIN
				UPDATE ClientAtsTxn SET MappingClientID=@MappingClientID
				WHERE ClientID = @ClientID				
			END		
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

