
CREATE PROCEDURE[Usp_SC_GetAllCompanyNameAutoComplete]
-- =============================================
-- Author:		Aravindhan.R
-- Create date: 12-10-2021
-- Description:	Client Name List for Autocomplete
-- EXEC Command: Exec [usp_sc_GetAllCompanyNameAutoComplete] com
-- =============================================
@CompanyName varchar(500)=NULL
AS
BEGIN
	BEGIN TRY
			IF(@CompanyName is not null and @CompanyName<>'')
				BEGIN
				select Distinct CM.ClientName,CM.ClientID from ClientHiringManagerMaster  CHM with (NOLOCK)
				inner join clientmaster CM with (NOLOCK) on CHM.ClientID = CM.ClientID 
				
				where CM.ClientName like + @CompanyName + '%' 
				ORDER BY CM.ClientName
						
				OPTION (RECOMPILE);
			END
		ELSE
			BEGIN
				select Top 1 CM.ClientName,CM.ClientID from ClientHiringManagerMaster  CHM with (NOLOCK)
				inner join clientmaster CM with (NOLOCK) on CHM.ClientID = CM.ClientID 
				
				OPTION (RECOMPILE);
			END			
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

