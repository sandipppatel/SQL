


CREATE PROCEDURE [Beta_usp_GetAll_ContractMaster_Canada]
	-- =============================================
	-- Author		: Kruti Tur
	-- Create date	: 12-Dec-2023
	-- Description	: Get All Record of dbo.ContractMaster For Canada Contract Generate
	--Parameters	: Exec [Beta_usp_GetAll_ContractMaster_Canada] 1,258
	-- =============================================
	@CompanyID tinyint = 1	
	,@StateID int = 1	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		DECLARE @OntarioContractId INT =0,@BritishColumbiaContractId INT =0,@AlbertaContractId INT =0;
		DECLARE @OntarioStateId INT =0,@BritishColumbiaStateId  INT =0,@AlbertaStateId  INT =0;
		DECLARE @ContractID INT=0;

		SET @OntarioContractId=CAST((SELECT keyvalue from AppConfig WITH(NOLOCK) where keytext='ContractDocumentCanada.OntarioContractId' and CompanyID=@CompanyID) AS int);
		SET @BritishColumbiaContractId=CAST((SELECT keyvalue from AppConfig WITH(NOLOCK) where keytext='ContractDocumentCanada.BritishColumbiaContractId' and CompanyID=@CompanyID) AS INT);
		SET @AlbertaContractId=CAST((SELECT keyvalue from AppConfig WITH(NOLOCK) where keytext='ContractDocumentCanada.AlbertaContractId' and CompanyID=@CompanyID) AS INT);

		SELECT @OntarioStateId =CAST(KeyValue as INT)FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.Ontario'
		SELECT @BritishColumbiaStateId =CAST(KeyValue as INT) FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.BritishColumbia'
		SELECT @AlbertaStateId =CAST( KeyValue as INT) FROM AppConfig WITH(NOLOCK) WHERE KeyText='ContractDocumentCanada.Alberta'
 
			IF @StateID = @OntarioStateId 
				BEGIN
				 SELECT @ContractID =  @OntarioContractId
				END

				IF @StateID = @BritishColumbiaStateId 
				BEGIN
				 SELECT @ContractID =  @BritishColumbiaContractId
				END

				IF @StateID = @AlbertaStateId 
				BEGIN
				 SELECT @ContractID =  @AlbertaContractId
				END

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
			INNER JOIN ContractTypeMaster ctm WITH(NOLOCK) on ctm.ContractTypeID=cm.ContractTypeID
			INNER JOIN CompanyMaster cpm WITH(NOLOCK) on cpm.CompanyID=cm.CompanyID
			AND (
				(cm.ContractID=@ContractID AND @ContractID>0)
					OR
				(@ContractID=0 AND cm.ContractID NOT IN (@OntarioContractId,@BritishColumbiaContractId,@AlbertaContractId) )
				)
		WHERE cm.CompanyID=@CompanyID AND CountryID = 6
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

