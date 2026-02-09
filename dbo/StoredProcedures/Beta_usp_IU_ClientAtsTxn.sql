
CREATE PROCEDURE [dbo].[Beta_usp_IU_ClientAtsTxn]
-- =============================================
-- Author        : Haresh Kyada
-- Created On    : 06/22/2021
-- Description   : Handles insert/update operations for Client ATS transactions.
-- Parameters    : EXEC Beta_usp_IU_ClientAtsTxn  
--
-- Notes: BY Haresh Kyada
-- The update statement was removed because the database is now merged, 
-- and mapping ClientID with SourceAbledClientID is no longer required.
-- ⚠️ Do not remove this comment — doing so may affect the Employer Dashboard 
-- count in the RangamWorks module.
--
-- =============================================
-- Update History:
-- ----------------------------------------------------------------------------------
-- Date        | Updated By     | Description
-- ------------|----------------|---------------------------------------------------
-- 08/04/2025  | Haresh Kyada   | Removed ClientID to SourceAbledClientID mapping 
--             |                | logic as it's no longer needed post DB merge. 
--             |                | Note added for RangamWorks dashboard dependency.
-- =============================================

@ClientAtsTxnID INT =0, 
@ClientID INT =0, 
@MappingClientID int= 0,
@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT=0
		
		
		IF(NOT EXISTS
           (
               SELECT 1
               FROM dbo.ClientAtsTxn WITH(NOLOCK)
               WHERE ClientID = @ClientID AND CompanyID=@CompanyID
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
						SET @ID=IDENT_CURRENT('ClientAtsTxn')							
					END	
			END	
		--ELSE
		--	BEGIN
		--				UPDATE ClientAtsTxn SET MappingClientID=@MappingClientID
		--				WHERE ClientID = @ClientID AND CompanyID=@CompanyID
				
		--	END
		Select @ID
		SET NOCOUNT OFF;
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

