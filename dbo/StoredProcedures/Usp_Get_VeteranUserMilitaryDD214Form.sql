CREATE PROCEDURE [Usp_Get_VeteranUserMilitaryDD214Form]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 8-12-2016
	-- Updated by	: Haresh Kyada
	-- =============================================
	@VeteranUserMilitaryDD214FormID INT = 0	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		
		
		select doc.VeteranUserMilitaryDD214FormID
			,doc.DocumentContent
			,doc.DocumentExtension
			,doc.DocumentName
			,doc.DocumentType
			from VeteranUserMilitaryDD214Form doc with(nolock)
				
			 where VeteranUserMilitaryDD214FormID=@VeteranUserMilitaryDD214FormID

		
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

