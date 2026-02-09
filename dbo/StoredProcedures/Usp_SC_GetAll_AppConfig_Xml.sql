
CREATE PROCEDURE [Usp_SC_GetAll_AppConfig_Xml]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 28 NOV 2022
	-- Description	: Get App config for generate xml		
AS
BEGIN
	BEGIN TRY
		DECLARE @ID INT=0;
		DECLARE @firstRecord INT;		

		select isnull((SELECT  
				PT.ClientID as '@Name'
				,isnull((SELECT  					
				KeyText as '@Key'
				,KeyValue as '@Value'
				FROM AppConfig AN
				WHERE AN.clientID=PT.ClientID
				FOR XML PATH('ConfingSettings'), TYPE
				),'')


				FROM ClientMAster PT
				inner join AppConfig app on app.clientID=PT.clientID		
				group by ClientName,PT.ClientID
				FOR XML PATH('ClientName'), TYPE
				),'') 
			  	
			
		FOR XML PATH('ApiConfiguration')
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

