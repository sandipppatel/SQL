

CREATE PROCEDURE [Usp_SC_IU_AddressMaster]
-- =============================================
-- Author		: Sunil Patel
-- Create date	: 18th April 2022
-- Description	: Insert/update AddressMaster
-- Parameters	: Exec [Usp_SC_IU_AddressMaster]  'Somerset New Jersey',NULL,'08873',1
-- =============================================
--Add the parameters for the stored procedure here		
@Address1  VARCHAR(200) = NULL,
@Address2  VARCHAR(200) = NULL,
@ZIPCodeID INT= 0,
@AddressID INT= 0,
@CompanyID INT=1,
@ID INT OUTPUT
AS
BEGIN
    BEGIN TRY 
       SET NOCOUNT ON; 
       IF(@ZIPCodeID>0)				
           BEGIN 
				IF NOT EXISTS(SELECT 1 FROM [AddressMaster] WITH (NOLOCK) WHERE AddressID = @AddressID) 
					BEGIN
						INSERT INTO [dbo].[AddressMaster](
							Address1
							,Address2
							,ZIPCodeID
							,CompanyID
							)
                        VALUES(
							RTRIM(LTRIM(@Address1))
							,RTRIM(LTRIM(@Address2))
							,@ZIPCodeID
							,@CompanyID
                        )
						SET @ID = IDENT_CURRENT('AddressMaster');
					END                              
               ELSE
					BEGIN
						UPDATE [dbo].[AddressMaster]
						SET
							Address1 = RTRIM(LTRIM(@Address1)),
							Address2 = RTRIM(LTRIM(@Address2)),
							ZIPCodeID = @ZIPCodeID
                        WHERE addressid = @AddressID;
                        SET @ID = @AddressID;
                   END
           END
    END TRY
    BEGIN CATCH
        EXEC dbo.Usperrorhandling;
    END CATCH;
END;

GO

