
CREATE PROCEDURE [usp_IU_AddressMaster]
-- =============================================
-- Author		: nikita
-- Create date	: 06-10-2015
-- Description	: Insert/update AddressMaster
-- Parameters	: Exec [usp_IU_AddressMaster]  'Somerset New Jersey',NULL,'08873',1
-- =============================================
-- Add the parameters for the stored procedure here		
       @Address1 VARCHAR(200)=NULL
	  ,@Address2  VARCHAR(200)=NULL
	  ,@ZIPCode NVARCHAR(15)=NULL
	  ,@ZIPCodeID INT = 0
	  ,@AddressID int =0
	  ,@ID int output
AS
BEGIN
  BEGIN try 
    -- SET NOCOUNT ON added to prevent extra result sets from 
    SET nocount ON; 

    --DECLARE @ZIPCodeID INT=0 
	IF(@ZIPCodeID = 0)
	BEGIN
		SELECT TOP 1 @ZIPCodeID = zipcodeid FROM   zipcodemaster WITH (nolock) WHERE  zipcode = RTRIM(LTRIM(@ZIPCode)) 
	END

    IF( @ZIPCodeID <> 0 ) 
      BEGIN 
          --IF( @AddressID = 0 ) --- Comment by Sandip patel on 01022016
          IF (@AddressID = 0  or NOT EXISTS (SELECT 1 FROM [AddressMaster] WITH(NOLOCK) WHERE  AddressID = @AddressID  )) 
          --insert 
            BEGIN 
                INSERT INTO [dbo].[AddressMaster] 
                            ([address1], 
                             [address2], 
                             [zipcodeid]) 
                VALUES      ( RTRIM(LTRIM(@Address1)), 
                              RTRIM(LTRIM(@Address2)), 
                              @ZIPCodeID ) 

                SET @ID=IDENT_CURRENT('AddressMaster') 
            END 
          --update 
          ELSE 
            BEGIN 
                UPDATE [dbo].[AddressMaster] 
                SET    [address1] = RTRIM(LTRIM(@Address1)), 
                       [address2] = RTRIM(LTRIM(@Address2)), 
                       [zipcodeid] = @ZIPCodeID 
                WHERE  addressid = @AddressID 

                SET @ID=@AddressID 
            END 
      END 

    --SELECT @ID 
END try 

BEGIN catch 
    EXEC dbo.Usperrorhandling 
END catch; 
END

GO

