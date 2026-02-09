
CREATE PROCEDURE[usp_SC_U_FieldGlassReq]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 11 NOV 2022
-- Description	: update score 
/*Parameters	: Exec [usp_SC_U_FieldGlassReq] 
*/
(
@FieldglassID INT=0
,@JAI DECIMAL(9,2)=NULL
,@LAI DECIMAL(9,2)=NULL
)
AS
BEGIN
	BEGIN TRY
		UPDATE FieldGlassMaster
           SET JAI=@JAI
		   ,LAI=@LAI
		WHERE FieldglassID=@FieldglassID
		

		SELECT ScoreUrl FROM  FieldGlassMaster WITH(NOLOCK) WHERE FieldglassID=@FieldglassID
	END TRY
	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

