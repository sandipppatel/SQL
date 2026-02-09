
CREATE PROCEDURE [Beta_usp_IU_PortalNameMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update PortalNameMaster for individual 
-- Parameters	: Exec [Usp_IU_PortalNameMaster] 1,N'Monster'
-- =============================================
 @PortalNameID INT=0
,@PortalNameText VARCHAR(50)= ''
,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT
			IF(@PortalNameText <> '' AND @PortalNameText IS NOT NULL)
			BEGIN
				IF (@PortalNameID =0 OR NOT EXISTS (SELECT 1 FROM PortalNameMaster WHERE PortalNameID = @PortalNameID))
					BEGIN
						INSERT INTO [dbo].PortalNameMaster (
							PortalNameText	
							,CompanyID 				
							)
						VALUES (
							RTRIM(LTRIM(@PortalNameText))
							,@CompanyID 
							)

						SET @ID = IDENT_CURRENT('PortalNameMaster')
					END
				ELSE
					BEGIN
						UPDATE [dbo].PortalNameMaster
								SET PortalNameText = RTRIM(LTRIM(@PortalNameText))					
								,CompanyID=@CompanyID
						WHERE PortalNameID = @PortalNameID

						SET @ID = @PortalNameID
					END
			END
		SELECT @ID

	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

