CREATE PROCEDURE [Beta_usp_Get_AlternatePointOfContact]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 08/16/2021
-- Description	: get the existing alternate point of contact of consultants 
-- =============================================
@BackgroundAndDrugCheckID INT =0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		IF(@BackgroundAndDrugCheckID<>0)
			BEGIN
				SELECT AlternatePointOfContactID
					,ContactName as AlternateName
					,ContactNumber  as AlternateContact
					,Email as AlternateEmail
					,RelationshipOfContact as RelationshipOfContact
					,BackgroundAndDrugCheckID 
				FROM AlternatePointOfContact WITH (NOLOCK) WHERE BackgroundAndDrugCheckID=@BackgroundAndDrugCheckID
			END
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

