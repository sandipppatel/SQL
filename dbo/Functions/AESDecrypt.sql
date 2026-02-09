CREATE FUNCTION [dbo].[AESDecrypt]
(@Text NVARCHAR (500) NULL)
RETURNS NVARCHAR (MAX)
AS
 EXTERNAL NAME [Rangam.Cryptography.Sql].[Rangam.Cryptography.Sql.CryptoHelpers].[DecryptV3]


GO

