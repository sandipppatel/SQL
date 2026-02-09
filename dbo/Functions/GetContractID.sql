CREATE FUNCTION [dbo].[GetContractID]
(
    @JID int
)
RETURNS int
AS
begin

Declare @CID int 

if (@JID is null)
	begin
		set @CID=9
	end
else
	begin
		if (@JID=1 or @JID=2 or @JID=8 or @JID=9 or @JID=10 or @JID=11 or @JID=27  or @JID=44 or @JID=32 or @JID=3)
			begin
				set @CID=1
			end
		else if (@JID=15 or @JID=24)
			begin
				set @CID=9
			end
		else if (@JID=12 or @JID=22 or @JID=26 or @JID=14)
			begin
				set @CID=2
			end
		else if (@JID=4)
			begin
				set @CID=5
			end
		else if (@JID=5 or @JID=25)
			begin
				set @CID=4
			end
		else if (@JID=13)
			begin
				set @CID=6
			end
		else if (@JID=17)
			begin
				set @CID=7
			end
		else if (@JID=16)
			begin
				set @CID=3
			end
		else if (@JID=18 or @JID=19 or @JID=21 or @JID=29 or @JID=36)
			begin
				set @CID=9
			end
		end
	return @CID
end

GO

