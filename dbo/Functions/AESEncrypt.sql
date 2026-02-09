CREATE FUNCTION [dbo].[AESEncrypt]
(@Text NVARCHAR (500) NULL)
RETURNS NVARCHAR (MAX)
AS
 EXTERNAL NAME [Rangam.Cryptography.Sql].[Rangam.Cryptography.Sql.CryptoHelpers].[EncryptV3]


GO

