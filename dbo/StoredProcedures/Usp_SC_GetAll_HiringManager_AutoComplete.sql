
CREATE PROCEDURE [Usp_SC_GetAll_HiringManager_AutoComplete]
-- ==========================================================================
-- Desc:      GetAll  Hiring Manager
-- Auth:      Haresh Kyada
-- Date:      06/02/2022
-- EXEC       Usp_SC_GetAll_HiringManager_AutoComplete '5'
-- ==========================================================================
@ClientID INT = 0
,@Email VARCHAR(50)= NULL
AS
    BEGIN
        SET NOCOUNT ON;
        BEGIN TRY
			
			IF(@email='')
				BEGIN
					SET @email=null
				END

			SELECT TOP 20
				CHM.ClientHiringManagerID	
				,ClientHiringManagerName	
				,Email
			FROM ClientHiringmanagerMaster CHM WITH(NOLOCK)
			INNER JOIN ClientUserTxn cut WITH(NOLOCK)
				ON cut.ClientHiringManagerID=CHM.ClientHiringManagerID
			INNER JOIN UserMaster UM WITH(NOLOCK)
				ON um.UserID=CUT.UserID
			WHERE ((@Email IS NOT NULL AND @Email <> '' AND Email LIKE @Email+'%')) 
				AND CHM.ClientID=@ClientID AND UM.IsActive=1
		END TRY
        BEGIN CATCH
            EXEC dbo.Usperrorhandling;
        END CATCH;

        SET NOCOUNT OFF;
    END;

GO

