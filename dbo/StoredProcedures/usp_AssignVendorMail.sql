CREATE PROCEDURE [usp_AssignVendorMail] 
/*
Author		:	Sandip Patel
Updated On	:	20/08/2015	
Description :   Assign mail to Vendor............
Perameters	:   Exec [usp_AssignVendorMail] @VendorEmails  = 
*/
(
	@VendorEmails VARCHAR(max) = NULL
)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		--set @ContractTypeIDs=SUBSTRING(@ContractTypeIDs,0,len(@ContractTypeIDs))
				
		
		DECLARE @tblVendor TABLE (
			rowId INT
			,VendorMail nvarchar(255)
			)

		INSERT INTO @tblVendor
		SELECT *
		FROM DelimitedSplit8K(@VendorEmails, ',')

		
		Select tv.VendorMail,
		(Select VendorID from VendorMaster WITH(NOLOCK) where Email=tv.VendorMail )as VendorId
		 from @tblVendor tv
		
		
		
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

