
CREATE PROCEDURE [Beta_usp_GetAll_ContractMaster_Ireland]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 06-Nov-2023
	-- Description	: Get All Record of dbo.ContractMaster For Ireland Contract Generate
	--Parameters	: Exec [Beta_usp_GetAll_ContractMaster_Ireland] 
	-- =============================================
	@CompanyID tinyint = 1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT cm.ContractID
			  ,cm.ContractName
			  --,ContractNote
			  ,cm.CompanyID
			  ,cm.IsActive
			  ,cm.ContractTypeID
			  ,cpm.CompanyName
			  ,ctm.ContractTypeText
			  ,COUNT(0) OVER () AS TotalCount
		FROM ContractMaster cm WITH (NOLOCK)
			INNER JOIN ContractTypeMaster ctm on ctm.ContractTypeID=cm.ContractTypeID
			INNER JOIN CompanyMaster cpm on cpm.CompanyID=cm.CompanyID
		WHERE CM.CompanyID=@CompanyID AND CountryID = 3
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

