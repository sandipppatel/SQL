

CREATE PROCEDURE [Usp_SC_GetAll_AppConfigByDescription]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 05-06-2024
-- Description:	Get all app config by description
-- EXEC Usp_SC_GetAll_AppConfigByDescription @Description = 'CM.ControlType'
-- =============================================
@ClientID INT =NULL 
,@Description VARCHAR(250)=NULL
AS
BEGIN 
	SET NOCOUNT ON;

	SELECT KeyID
			,KeyText
			,KeyValue
			,AC.ClientID
			,CM.ClientName
			,AC.CompanyID
			,AC.Description 
		FROM AppConfig AC WITH(NOLOCK) 
		LEFT JOIN ClientMaster CM WITH(NOLOCK)
			ON CM.ClientID=AC.ClientID
		WHERE AC.Description = @Description AND ((@ClientID>0 AND AC.ClientID=@ClientID)
				OR((@ClientID=0 OR @ClientID IS NULL) AND 1=1))
END

GO

