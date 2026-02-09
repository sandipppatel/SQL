

CREATE PROCEDURE [Beta_usp_IU_AddressMaster]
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
	  ,@ZIPCodeID INT=NULL
	  ,@AddressID INT =0
	  ,@CompanyID TINYINT=null
	  ,@ID INT OUTPUT
AS
BEGIN
  BEGIN try 
    -- SET NOCOUNT ON added to prevent extra result sets from 
    SET nocount ON; 

    
    SELECT TOP 1 @ZIPCodeID = ZIPCodeID 
		FROM ZIPCodeMaster WITH (NOLOCK) 
			WHERE CompanyID=1 AND ZIPCode = RTRIM(LTRIM(@ZIPCode)) 

    IF( @ZIPCodeID <> 0 ) 
      BEGIN 
          IF (@AddressID = 0  OR NOT EXISTS (SELECT 1 FROM [AddressMaster] WITH(NOLOCK) WHERE  AddressID = @AddressID)) 
            BEGIN 
                INSERT INTO [dbo].[AddressMaster] 
                            ([address1], 
                             [address2], 
                             [zipcodeid]
							 ,CompanyID) 
                VALUES      ( RTRIM(LTRIM(@Address1)), 
                              RTRIM(LTRIM(@Address2)), 
                              @ZIPCodeID
							  ,@CompanyID ) 

                SET @ID=IDENT_CURRENT('AddressMaster') 
            END 
          --update 
          ELSE 
            BEGIN 
                UPDATE [dbo].[AddressMaster] 
                SET    [address1] = RTRIM(LTRIM(@Address1)), 
                       [address2] = RTRIM(LTRIM(@Address2)), 
                       [zipcodeid] = @ZIPCodeID 
					   ,CompanyID=@CompanyID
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

