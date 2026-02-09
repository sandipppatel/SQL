CREATE TYPE [dbo].[ClientContractTypeDocumentType] AS TABLE (
    [DocumentID]     INT NULL,
    [IsDocument]     BIT NULL,
    [IsOptional]     BIT NULL,
    [ContractTypeID] INT NULL,
    [IsContract]     BIT NULL,
    [IsClearance]    BIT NULL);


GO

