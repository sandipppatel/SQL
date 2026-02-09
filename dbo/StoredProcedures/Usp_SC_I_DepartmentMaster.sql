  
    
CREATE PROCEDURE[dbo].[Usp_SC_I_DepartmentMaster]      
-- =============================================      
-- Author:  Vishakha Thorave      
-- Create date: 04-05-2022      
-- Description: Insert Department      
-- exec Usp_SC_I_DepartmentMaster 'IT','IT',483,12463 
      
-- Revised History:      
--  Name : Sunil Patel      
-- Date : 31st Oct 2022      
-- DESC : Add new table DepartmentClientTxn with clientID and userid      
      
-- Revised History:      
--  Name : Sunil Patel      
-- Date : 9th Feb 2023      
-- DESC : Add new field IsActive on insertion 

--select top 5 * from ErrorHandling order by 1 desc

/*

INSERT INTO [dbo].[DepartmentMaster]      
          (DepartmentName,      
           DepartmentDescription  
     ,IsActive  
     ,CompanyID  
        )      
       VALUES      
          ('Test rangamWorks',      
           'Test Rangam Works',  
     1,  
     1)   
*/
-- =============================================      
@DepartmentName varchar(100) = NULL,      
@DepartmentDescription varchar(MAX) = NULL,      
@ClientID INT = 0,      
@UserID INT = 0      
AS      
BEGIN
    BEGIN TRY
        SET NOCOUNT ON;

        DECLARE @DepartmentID INT = 0;

        -- Check if department exists
        IF NOT EXISTS (
            SELECT 1
            FROM DepartmentMaster WITH (NOLOCK)
            WHERE DepartmentName = @DepartmentName
        )
        BEGIN
            INSERT INTO [dbo].[DepartmentMaster] (
                DepartmentName,
                DepartmentDescription,
                IsActive,
                CompanyID
            )
            VALUES (
                @DepartmentName,
                @DepartmentDescription,
                1,
                1
            );

            SET @DepartmentID = IDENT_CURRENT('DepartmentMaster');
        END
        ELSE
        BEGIN
            SELECT @DepartmentID = DepartmentID
            FROM DepartmentMaster WITH (NOLOCK)
            WHERE DepartmentName = @DepartmentName;
        END

        -- Check if already mapped to same client
        IF EXISTS (
            SELECT 1
            FROM DepartmentClientTxn WITH (NOLOCK)
            WHERE DepartmentID = @DepartmentID AND ClientID = @ClientID
        )
        BEGIN
            SELECT -1;
        END
        ELSE
        BEGIN
            -- Insert client mapping
            IF (ISNULL(@ClientID, 0) <> 0 AND ISNULL(@DepartmentID, 0) <> 0)
            BEGIN
                INSERT INTO [dbo].DepartmentClientTxn (
                    DepartmentID,
                    ClientID,
                    CreatedBy,
                    DepartmentDescription,
                    IsActive
                )
                VALUES (
                    @DepartmentID,
                    @ClientID,
                    @UserID,
                    RTRIM(LTRIM(@DepartmentDescription)),
                    1
                );

                SELECT @DepartmentID;
            END
        END

        SET NOCOUNT OFF;
    END TRY
    BEGIN CATCH
        SELECT 0;
        EXEC dbo.Usperrorhandling;
    END CATCH;
END;

GO

