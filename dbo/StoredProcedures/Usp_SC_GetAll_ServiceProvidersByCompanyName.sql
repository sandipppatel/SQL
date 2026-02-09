
CREATE PROCEDURE[Usp_SC_GetAll_ServiceProvidersByCompanyName] 
-- =============================================
-- Author:	    Brett Wertz
-- Create date: Feb 22, 2020
-- Description:	Get Service Provider List
-- EXEC  Usp_SC_GetAll_ServiceProvidersByCompanyName 'Goldman Sac'
-- =============================================
@SearchString VARCHAR(500) = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT TOP 3 CM.CompanyID,
            CM.CompanyName, 
            AM.Address1 AS [Address], 
            CTM.CityName, 
            SM.StateName,
            SM.StateShortName,
            ZM.ZIPCode, 
            CM.IsVerify
		FROM CompanyMaster CM WITH (NOLOCK) 
        LEFT JOIN CompanyContactTxn CCT ON CM.CompanyID = CCT.CompanyID
											AND CCT.CompanyContactTxnID = (SELECT TOP 1 CompanyContactTxnID FROM CompanyContactTxn
																			WHERE CM.CompanyID = CompanyContactTxn.CompanyID
																			ORDER BY CompanyContactTxnID ASC)
        INNER JOIN AddressMaster AM ON CCT.AddressID = AM.AddressID
        INNER JOIN ZIPCodeMaster ZM ON AM.ZIPCodeID = ZM.ZIPCodeID
        INNER JOIN CityMaster CTM ON ZM.CityID = CTM.CityID
        INNER JOIN StateMaster SM ON CTM.StateID = SM.StateID
		WHERE CM.IsActive = 1
		    AND CM.CompanyName like '%' + @SearchString + '%'
		ORDER BY CM.CompanyName ASC
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

