

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CREATE PROCEDURE [Beta_usp_IU_VendorAsSubContractor] 
--=======================================================
	-- Author :HARESH KYADA 
	-- Create date	: 09/13/2017
	--Description	:	VendorMaster_Subcontractor dtl...
 	--Parameters	:	EXEC	 [dbo].[usp_IU_VendorAsSubContractor]							
--====================================================================
@VendorID INT = 0
,@SubContractor VARCHAR(1000) = NULL
,@CompanyID TINYINT=NULL
AS

BEGIN
  BEGIN TRY
    SET NOCOUNT ON

    DECLARE @min INT
    DECLARE @max INT
    DECLARE @SubID INT
    DECLARE @tblSubcontractor TABLE
        (
          rowId INT,
          SubID INT
        )

    INSERT INTO @tblSubcontractor
		SELECT *
			FROM DelimitedSplit8K(@SubContractor, ',')
				where item <>''

    SELECT @min = MIN(rowid), @max = MAX(rowid)
		FROM @tblSubcontractor

    DELETE FROM VendorAsSubContractor WHERE VendorID = @VendorID
		  AND ClientID NOT IN ( SELECT SubID FROM @tblSubcontractor )

	INSERT INTO VendorAsSubContractor(ClientID,VendorID,CompanyID)
		SELECT SubID,@VendorID,@CompanyID FROM @tblSubcontractor
			WHERE SubID not in 
				( SELECT ClientID FROM  VendorAsSubContractor WITH(NOLOCK) 
					WHERE VendorID = @VendorID)
	

 
  END TRY
  BEGIN CATCH
    EXEC uspErrorHandling
  END CATCH;
END

GO

